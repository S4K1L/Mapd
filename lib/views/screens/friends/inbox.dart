import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:wanderlink/views/base/profile_picture.dart';
import 'package:wanderlink/views/base/custom_networked_image.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import '../../../controllers/chat_controller.dart';
import '../../../models/message_model.dart';

class Inbox extends StatefulWidget {
  final int threadId;
  final String username;

  const Inbox({super.key, required this.threadId, required this.username});

  @override
  State<Inbox> createState() => _InboxState();
}

class _InboxState extends State<Inbox> {
  final _focus = FocusNode();
  final _textCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final chatController = Get.find<ChatController>(); // singleton

  StreamSubscription<MessageModel>? _rtSub;

  static const _blue = Color(0xff0584FE);
  static const _rxBubble = Color(0x0F000000);

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await chatController.openThread(widget.threadId);
      _jumpToBottom(animated: false);
    });

    _scrollCtrl.addListener(() {
      final nearTopOfList = _scrollCtrl.position.pixels >=
          _scrollCtrl.position.maxScrollExtent - 48;
      if (nearTopOfList) chatController.loadMore();
    });

    ever<List<MessageModel>>(chatController.messages, (_) {
      if (_isNearBottom()) _jumpToBottom();
    });

    _rtSub = chatController.watchThread(widget.threadId).listen((msg) {
      if (_isNearBottom()) _jumpToBottom();
    });
  }

  @override
  void dispose() {
    _rtSub?.cancel();
    _focus.dispose();
    _textCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return CustomScaffold(
      title: widget.username,
      hasNavbar: false,
      isScrollable: false,
      navbarPadding: false,
      appbarPadding: false,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Obx(() {
              final items = _dedupeMessages(chatController.messages);

              if (items.isEmpty) {
                return const Center(
                  child:
                  Text("Say hi 👋", style: TextStyle(color: Colors.black54)),
                );
              }

              return Align(
                alignment: Alignment.bottomCenter,
                child: ListView.builder(
                  controller: _scrollCtrl,
                  reverse: true,
                  padding: const EdgeInsets.only(top: 6, bottom: 12),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final msg = items[i];
                    final showTime =
                        (i == 0) || (i % 5 == 0 && i != items.length - 1);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (showTime)
                          _TimeStamp(time: _prettyTime(msg.createdAt)),
                        _MessageBubble(
                          msg: msg,
                          size: size,
                          blue: _blue,
                          rxBubble: _rxBubble,
                        ),
                      ],
                    );
                  },
                ),
              );
            }),
          ),
        ),
        _InputBar(
          controller: _textCtrl,
          focusNode: _focus,
          onSend: _sendText,
          onPickImage: _pickImage,
          onCaptureImage: _captureImage,
          blue: _blue,
        ),
      ],
    );
  }

  // 1) ONLY TEXT
  void _sendText() {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;
    chatController.send(
      threadId: widget.threadId,
      text: text,
    );

    _textCtrl.clear();
    _jumpToBottom();
  }

// 2) IMAGE WITH OPTIONAL TEXT (from gallery)
  Future<void> _pickImage() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;

    final caption = _textCtrl.text.trim();
    await chatController.send(
      threadId: widget.threadId,
      text: caption.isNotEmpty ? caption : null,
      attachment: File(file.path),
    );

    _textCtrl.clear();
    _jumpToBottom();
  }

// 3) IMAGE WITH OPTIONAL TEXT (from camera)
  Future<void> _captureImage() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.camera);
    if (file == null) return;

    final caption = _textCtrl.text.trim();
    await chatController.send(
      threadId: widget.threadId,
      text: caption.isNotEmpty ? caption : null, // null if no caption
      attachment: File(file.path),               // <-- use attachment:
    );

    _textCtrl.clear();
    _jumpToBottom();
  }


  bool _isNearBottom() {
    if (!_scrollCtrl.hasClients) return true;
    final delta =
    (_scrollCtrl.position.pixels - _scrollCtrl.position.minScrollExtent)
        .abs();
    return delta < 96;
  }

  void _jumpToBottom({bool animated = true}) {
    if (!_scrollCtrl.hasClients) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _scrollCtrl.position.minScrollExtent;
      if (animated) {
        _scrollCtrl.animateTo(
          target,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      } else {
        _scrollCtrl.jumpTo(target);
      }
    });
  }

  String _prettyTime(DateTime? dt) {
    if (dt == null) return "11:40";
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return "$h:$m";
  }

  List<MessageModel> _dedupeMessages(List<MessageModel> source) {
    if (source.isEmpty) return source;
    final seen = <String>{};
    final result = <MessageModel>[];

    for (final m in source) {
      final id = (m.id?.toString().trim() ?? '');
      final created = m.createdAt;
      final minuteBucket = created == null
          ? 'null'
          : '${created.year}-${created.month}-${created.day}-${created.hour}-${created.minute}';

      final contentKey = (m.messageType == 'image')
          ? 'img:${m.attachment ?? ''}'
          : 'txt:${(m.content ?? "").toString()}';

      final key = id.isNotEmpty
          ? 'id:$id'
          : 'hk:${m.isMe ? "me" : "them"}|$contentKey|$minuteBucket';

      if (seen.contains(key)) continue;
      seen.add(key);
      result.add(m);
    }

    return result;
  }
}

class _TimeStamp extends StatelessWidget {
  const _TimeStamp({required this.time});
  final String time;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Center(
      child: Text(
        time,
        style: const TextStyle(fontSize: 11, color: Colors.black54),
      ),
    ),
  );
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble(
      {required this.msg,
        required this.size,
        required this.blue,
        required this.rxBubble});
  final MessageModel msg;
  final Size size;
  final Color blue;
  final Color rxBubble;

  @override
  Widget build(BuildContext context) {
    final maxW = size.width * (msg.isMe ? 0.78 : 0.72);

    if (msg.isMe) {
      return Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxW),
                child: msg.messageType == "text"
                    ? Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xff0584FE), Color(0xff2B9BFF)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    msg.content.toString(),
                    style: const TextStyle(
                        fontSize: 15, height: 1.25, color: Colors.white),
                  ),
                )
                    : ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: CustomNetworkedImage(
                      url: msg.attachment!, width: 221, height: 121),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfilePicture(
              image: msg.sender.profilePic, size: 28, borderWidth: 0),
          const SizedBox(width: 16),
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxW),
              child: msg.messageType == "text"
                  ? Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                    color: rxBubble,
                    borderRadius: BorderRadius.circular(18)),
                child: Text(
                  msg.content.toString(),
                  style: const TextStyle(
                      fontSize: 15,
                      height: 1.25,
                      color: Colors.black87),
                ),
              )
                  : ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: CustomNetworkedImage(
                    url: msg.attachment!, width: 221, height: 121),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.focusNode,
    required this.onSend,
    required this.onPickImage,
    required this.onCaptureImage,
    required this.blue,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;
  final VoidCallback onPickImage;
  final VoidCallback onCaptureImage;
  final Color blue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 8, left: 21, right: 16),
      decoration: const BoxDecoration(color: Colors.white),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            GestureDetector(
              onTap: onCaptureImage,
              child: CustomSvg(
                  asset: "assets/icons/camera_blue.svg",
                  size: 22,
                  color: blue),
            ),
            const SizedBox(width: 11),
            GestureDetector(
              onTap: onPickImage,
              child: CustomSvg(
                  asset: "assets/icons/gallery.svg", size: 22, color: blue),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(18)),
                child: Center(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    onTapOutside: (_) => focusNode.unfocus(),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      isCollapsed: true,
                      hintText: "Aa",
                    ),
                    style: const TextStyle(fontSize: 15),
                    cursorColor: blue,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => onSend(),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            GestureDetector(
                onTap: onSend,
                child: Icon(Icons.send, size: 25, color: blue)),
          ],
        ),
      ),
    );
  }
}
