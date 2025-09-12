// controllers/chat_controller.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' as hp;
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import '../models/message_model.dart';
import '../models/thread_model.dart';
import '../services/api_service.dart';
import '../services/shared_prefs_service.dart';
import '../services/socket_manager.dart';

class ChatController extends GetxController {
  final api = ApiService();
  final UserController userController = Get.put(UserController());

  // ---------- state ----------
  final messages = <MessageModel>[].obs;
  final threads = <ThreadModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;

  final Set<String> _seen = {};

  // paging
  String? _nextUrl;
  int? _activeThreadId;

  // identity / auth
  String? _currentUserIdStr;
  String? _token;

  StreamSubscription<String>? _socketSub;
  StreamSubscription<Map<String, dynamic>>? _typingSub;

  // per-thread realtime stream
  final Map<int, StreamController<MessageModel>> _threadStreams = {};
  Stream<MessageModel> watchThread(int threadId) =>
      (_threadStreams[threadId] ??= StreamController<MessageModel>.broadcast()).stream;

  @override
  void onInit() {
    super.onInit();
    _loadIdentity();
  }

  @override
  void onClose() {
    _socketSub?.cancel();
    _typingSub?.cancel();
    for (final c in _threadStreams.values) { c.close(); }
    _threadStreams.clear();
    SocketApi.disconnect();
    super.onClose();
  }

  Future<void> _loadIdentity() async {
    _token ??= await SharedPrefsService.get('token');
    _currentUserIdStr ??= userController.userInfo.value!.id.toString();
    debugPrint("Identity: $_currentUserIdStr");
    debugPrint("Token: $_token");
  }

  // ============================================================
  // THREADS
  // ============================================================
  Future<void> getAllThreads() async {
    await _loadIdentity();
    isLoading.value = true;
    try {
      final res = await api.get("api/v1/chat/threads/", authReq: true);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final List<dynamic> raw = body is List
            ? body
            : (body is Map && body['results'] is List)
            ? body['results']
            : (body is Map && body['data'] is List)
            ? body['data']
            : <dynamic>[];
        threads.value = raw.map((e) => ThreadModel.fromJson(Map<String, dynamic>.from(e))).toList();
      } else {
        debugPrint("getAllThreads failed: ${res.statusCode} ${res.body}");
        Get.snackbar("Error", "Failed to load conversations (${res.statusCode})");
      }
    } catch (e) {
      debugPrint("❌ getAllThreads error: $e");
      Get.snackbar("Error", "Failed to load conversations");
    } finally {
      isLoading.value = false;
    }
  }

  // ============================================================
  // OPEN THREAD + HISTORY
  // ============================================================
  Future<void> openThread(int threadId) async {
    await _loadIdentity();

    if (_activeThreadId != threadId) {
      _activeThreadId = threadId;
      _seen.clear();
      messages.clear();
      _nextUrl = null;
      _socketSub?.cancel();
      _typingSub?.cancel();
      SocketApi.disconnect();
    }

    await getMessages(threadId);
    _attachSocket(threadId);
  }

  Future<void> getMessages(int threadId) async {
    isLoading.value = true;
    try {
      final res = await api.get("api/v1/chat/messages/?thread=$threadId", authReq: true);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final List<dynamic> raw = body is List
            ? body
            : (body is Map && body['results'] is List)
            ? body['results']
            : (body is Map && body['data'] is List)
            ? body['data']
            : <dynamic>[];

        _nextUrl = (body is Map && body['next'] != null) ? body['next'].toString() : null;

        final parsedAsc = raw.map<MessageModel>((e) {
          final m = _fromHistoryPayload(Map<String, dynamic>.from(e));
          _seen.add(m.id);
          return m;
        }).toList();

        messages.value = parsedAsc.reversed.toList(); // reverse:true list
      } else {
        debugPrint("getMessages failed: ${res.statusCode} ${res.body}");
        Get.snackbar("Error", "Failed to load messages (${res.statusCode})");
      }
    } catch (e) {
      debugPrint("❌ getMessages error: $e");
      Get.snackbar("Error", "Failed to load messages");
    } finally {
      isLoading.value = false;
    }
  }


  Future<void> loadMore() async {
    if (_nextUrl == null || _nextUrl!.isEmpty || isLoadingMore.value) return;
    isLoadingMore.value = true;
    try {
      final url = normalizeApiUrl(_nextUrl!);
      debugPrint("=====> Normal  Url $_nextUrl");
      debugPrint("=====> Normal  After $url");
      final res = await api.get(url, authReq: true);


      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final List<dynamic> raw = body is List
            ? body
            : (body is Map && body['results'] is List)
            ? body['results']
            : (body is Map && body['data'] is List)
            ? body['data']
            : <dynamic>[];

        _nextUrl = (body is Map && body['next'] != null) ? body['next'].toString() : null;

        final parsedAsc = raw.map<MessageModel>((e) => _fromHistoryPayload(Map<String, dynamic>.from(e))).toList();
        final olderNewestFirst = parsedAsc.reversed.toList();

        for (final m in olderNewestFirst) {
          if (_seen.add(m.id)) messages.add(m);
        }
      } else {
        debugPrint("loadMore failed: ${res.statusCode} ${res.body}");
      }
    } catch (e) {
      debugPrint("❌ loadMore error: $e");
    } finally {
      isLoadingMore.value = false;
    }
  }

  String _normalizeUrl(String url) {
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    return url.startsWith('/') ? url.substring(1) : url;
  }

  String normalizeApiUrl(String url) {
    const base = "http://10.10.12.111:8000/";
    // Remove the base if it repeats at the start
    if (url.startsWith(base)) {
      // cut off the first base and return the rest
      return url.substring(base.length);
    }
    return url;
  }

  // ============================================================
  // SOCKET
  // ============================================================
  void _attachSocket(int threadId) {
    SocketApi.init(threadId, token: _token);

    _socketSub?.cancel();
    _socketSub = SocketApi.messageStream.listen((raw) {
      try {
        final decoded = jsonDecode(raw);

        if (decoded is Map && decoded['error'] != null) {
          debugPrint("❗ WS error payload: ${decoded['error']}");
          Get.snackbar("Chat", decoded['error'].toString());
          return;
        }

        final msg = _fromSocketPayload(Map<String, dynamic>.from(decoded));
        final msgThreadId = int.tryParse(msg.thread.toString());
        if (msgThreadId == null || _activeThreadId != msgThreadId) return;

        bool replaced = false;

        // 1) Best: replace by client_temp_id
        final clientTempId = (decoded is Map && decoded['client_temp_id'] != null)
            ? decoded['client_temp_id'].toString()
            : '';
        if (clientTempId.isNotEmpty) {
          final idx = messages.indexWhere((m) => m.id == clientTempId);
          if (idx != -1) {
            messages[idx] = msg;
            _seen.remove(clientTempId);
            _seen.add(msg.id);
            replaced = true;
          }
        }

        // 2) Fallback: same-sender text with same content within a short window
        if (!replaced && msg.sender.isMe && msg.messageType == 'text') {
          final now = DateTime.now();
          final idx = messages.indexWhere((m) {
            if (!m.sender.isMe) return false;
            if (m.messageType != 'text') return false;
            if ((m.content ?? '') != (msg.content ?? '')) return false;
            final a = m.createdAt ?? now;
            final b = msg.createdAt ?? now;
            return a.difference(b).inSeconds.abs() <= 10;
          });
          if (idx != -1) {
            final tempId = messages[idx].id;
            messages[idx] = msg;
            _seen.remove(tempId);
            _seen.add(msg.id);
            replaced = true;
          }
        }

        // 3) If nothing to replace, insert only if unseen
        if (!replaced && _seen.add(msg.id)) {
          messages.insert(0, msg); // reverse:true
        }

        // update threads list
        final ti = threads.indexWhere((t) => t.id == msgThreadId);
        if (ti != -1) {
          threads[ti] = threads[ti].copyWith(
            lastMessage: msg,
            updatedAt: msg.createdAt,
          );
        }
      } catch (e) {
        debugPrint("⚠️ WS parse error: $e");
      }
    });

    _typingSub?.cancel();
    _typingSub = SocketApi.typingStream.listen((evt) {
      debugPrint("💬 typing evt: $evt");
    });
  }


  // ============================================================
  // SENDING  (matches your send-data screenshot)
  // ============================================================

  /// Unified sender:
  /// - text only → WebSocket JSON: { type:"message", thread, message_type:"text", content?, is_like? }
  /// - image (with/without text) → multipart form-data:
  ///     thread, message_type:"image", content?, attachment(file), is_like?
  Future<void> send({
    required int threadId,
    String? text,
    File? attachment,
    bool? isLike,
  }) async {
    final hasText = text != null && text.trim().isNotEmpty;
    final hasFile = attachment != null && await attachment.exists();
    final likeProvided = isLike != null;

    if (!hasText && !hasFile && !likeProvided) {
      debugPrint('⚠️ send(): nothing to send');
      return;
    }

    if (hasText && !hasFile) {
      await _sendTextOverSocket(
        threadId: threadId,
        content: text!.trim(),
        isLike: isLike, // optional
      );
      return;
    }

    await _sendMultipart(
      threadId: threadId,
      text: hasText ? text.trim() : '',
      file: hasFile ? attachment : null,
      isLike: isLike, // optional
    );
  }

  /// Text over WebSocket – includes `type: "message"` (required by your consumer)
  Future<void> _sendTextOverSocket({
    required int threadId,         // kept for signature parity (unused by WS)
    String? content,
    bool? isLike,                  // ignored by WS per your payload
  }) async {
    final text = (content ?? '').trim();
    if (text.isEmpty) return;

    // optimistic insert
    final tempId = const Uuid().v4();
    final now = DateTime.now();
    final optimistic = MessageModel(
      id: tempId,
      thread: threadId.toString(),
      messageType: 'text',
      content: text,
      attachment: null,
      isLike: false,
      isRead: true,
      createdAt: now,
      sender: UserMini(
        id: _currentUserIdStr ?? '',
        email: '',
        username: '',
        fullName: '',
        profilePic: '',
        isMe: true,
      ),
    );
    _seen.add(tempId);
    messages.insert(0, optimistic);

    // 🔥 Send a client_temp_id so we can match/replace when the echo comes back
    final int senderId = int.tryParse(_currentUserIdStr ?? '') ?? 0;
    final payload = <String, dynamic>{
      "type": "message",
      "sender_id": senderId,
      "message": text,
      "attachment": "",
      "client_temp_id": tempId,  // 👈 important
      // Optional (usually harmless even if server ignores):
      "thread": threadId,
      "message_type": "text",
    };

    SocketApi.emit(payload);
  }




  /// Multipart form-data sender for file flows (image with/without caption)
  Future<void> _sendMultipart({
    required int threadId,
    String? text,
    File? file,
    bool? isLike,
  }) async {
    // ---------- optimistic insert ----------
    final tempId = const Uuid().v4();
    final now = DateTime.now();

    // Infer message_type from file mime (fallbacks keep your server happy)
    String _inferType(File? f) {
      if (f == null) return 'text';
      final mime = lookupMimeType(f.path) ?? '';
      if (mime.startsWith('image/')) return 'image';
      if (mime.startsWith('video/')) return 'video';
      return 'file'; // if your server only accepts 'image'/'text', switch this to 'image'
    }

    final optimistic = MessageModel(
      id: tempId, // ✅ use tempId so we can replace it later
      thread: threadId.toString(),
      messageType: _inferType(file),
      content: text,
      attachment: (file != null) ? 'uploading://${p.basename(file.path)}' : null,
      isLike: isLike ?? false,
      isRead: true,
      createdAt: now,
      sender: UserMini(
        id: _currentUserIdStr ?? '',
        email: '',
        username: '',
        fullName: '',
        profilePic: '',
        isMe: true,
      ),
    );
    _seen.add(tempId);
    messages.insert(0, optimistic);

    // ---------- build multipart ----------
    try {
      final messageType = _inferType(file);

      // Form fields — only include what exists
      final fields = <String, String>{
        'thread': threadId.toString(),
        'message_type': messageType,
        if (text != null && text.trim().isNotEmpty) 'content': text.trim(),
        if (isLike != null) 'is_like': isLike.toString(),
      };

      final files = <http.MultipartFile>[];
      if (file != null) {
        final filename = p.basename(file.path);
        final mime = lookupMimeType(file.path) ?? 'application/octet-stream';
        final length = await file.length();
        final stream = http.ByteStream(Stream.castFrom(file.openRead()));

        files.add(
          http.MultipartFile(
            'attachment',                // 🔑 server expects this field name
            stream,
            length,
            filename: filename,
            contentType: hp.MediaType.parse(mime),
          ),
        );
      }

      final resp = await api.postMultipart(
        'api/v1/chat/messages/',
        fields: fields,
        files: files,
        authReq: true,
      );

      final body = await resp.stream.bytesToString();

      // ---------- handle response ----------
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        try {
          final parsed = jsonDecode(body);
          Map<String, dynamic>? item;

          if (parsed is Map<String, dynamic>) {
            // Accept either direct object or {data:{...}} / {results:[...] }
            if (parsed['data'] is Map) {
              item = Map<String, dynamic>.from(parsed['data']);
            } else if (parsed['results'] is List && (parsed['results'] as List).isNotEmpty) {
              item = Map<String, dynamic>.from(parsed['results'][0]);
            } else {
              item = parsed;
            }
          }

          if (item != null) {
            final real = _fromHistoryPayload(item);
            final idx = messages.indexWhere((m) => m.id == tempId);
            if (idx != -1) {
              _seen.remove(tempId);
              _seen.add(real.id);
              messages[idx] = real;           // ✅ replace optimistic row
            } else if (_seen.add(real.id)) {
              messages.insert(0, real);
            }
          } else {
            debugPrint('ℹ️ multipart ok, non-standard body; waiting for WS echo');
          }
        } catch (_) {
          debugPrint('ℹ️ multipart ok, non-JSON body; waiting for WS echo');
        }
      } else {
        debugPrint('❌ upload failed: ${resp.statusCode} $body');
        Get.snackbar('Upload failed', 'Code ${resp.statusCode}');
        messages.removeWhere((m) => m.id == tempId);
        _seen.remove(tempId);
      }
    } catch (e) {
      debugPrint('❌ multipart error: $e');
      Get.snackbar('Upload failed', 'Network error');
      messages.removeWhere((m) => m.id == tempId);
      _seen.remove(tempId);
    }
  }


  // compatibility helper
  void sendMessage({required int threadId, required String text}) {
    _sendTextOverSocket(threadId: threadId, content: text.trim());
  }

  void sendLike({required int messageId}) {
    SocketApi.sendLike(messageId: messageId);
  }

  Timer? _typingDebounce;
  void setTyping(bool isTyping) {
    _typingDebounce?.cancel();
    _typingDebounce = Timer(const Duration(milliseconds: 250), () {
      SocketApi.sendTyping(isTyping: isTyping);
    });
  }

  // ============================================================
  // MAPPERS
  // ============================================================
  MessageModel _fromSocketPayload(Map<String, dynamic> map) {
    final id = (map['message_id'] ?? map['id'] ?? map['client_temp_id'] ?? const Uuid().v4()).toString();
    final sender = map['sender'] is Map ? Map<String, dynamic>.from(map['sender']) : <String, dynamic>{};
    final threadVal = map['thread'];
    final threadStr = threadVal == null ? '' : threadVal.toString();

    // 👇 prefer 'content', fall back to 'message'
    final dynamic content = map['content'] ?? map['message'];

    return MessageModel(
      id: id,
      thread: threadStr,
      messageType: (map['message_type'] ?? 'text').toString(),
      content: content,
      attachment: map['attachment'],
      isLike: map['is_like'] ?? false,
      isRead: map['is_read'] ?? false,
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
      sender: UserMini(
        id: sender['id']?.toString() ?? '',
        email: sender['email'] ?? '',
        username: sender['username'] ?? '',
        fullName: sender['full_name'] ?? '',
        profilePic: sender['profile_pic'] ?? '',
        isMe: _currentUserIdStr != null && sender['id']?.toString() == _currentUserIdStr,
      ),
    );
  }


  MessageModel _fromHistoryPayload(Map<String, dynamic> map) {
    final id = (map['message_id'] ?? map['id']).toString();
    final senderObj = (map['sender'] is Map) ? Map<String, dynamic>.from(map['sender']) : <String, dynamic>{};
    final threadVal = map['thread'];
    final threadStr = threadVal == null ? '' : threadVal.toString();

    return MessageModel(
      id: id,
      thread: threadStr,
      messageType: map['message_type'] ?? 'text',
      content: map['content'],
      attachment: map['attachment'],
      isLike: map['is_like'] ?? false,
      isRead: map['is_read'] ?? false,
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
      sender: UserMini(
        id: senderObj['id']?.toString() ?? '',
        email: senderObj['email'] ?? '',
        username: senderObj['username'] ?? '',
        fullName: senderObj['full_name'] ?? '',
        profilePic: senderObj['profile_pic'] ?? '',
        isMe: _currentUserIdStr != null && senderObj['id']?.toString() == _currentUserIdStr,
      ),
    );
  }
}
