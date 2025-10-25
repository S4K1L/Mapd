import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import 'package:wanderlink/services/api_service.dart';
import 'package:wanderlink/utils/show_snackbar.dart';

class FriendsAndFollowersController extends GetxController {
  final api = ApiService();
  final UserController userController = Get.put(UserController());

  // state
  final isLoading = false.obs;
  final isActioning = false.obs;

  // data
  final followerRequest = <Map<String, dynamic>>[].obs;
  final friends        = <Map<String, dynamic>>[].obs; // filtered friends (blocked removed)
  final followers      = <Map<String, dynamic>>[].obs;
  final blocked        = <Map<String, dynamic>>[].obs;

  @override
  onInit() {
    super.onInit();
    getFollowRequest();
    getBlockListId();
    fetchFriends();
  }


  /// Fetch friends & block list together, then filter ONLY the friends list.
  /// NOTE: We don't touch `blocked` observable here.
  Future<void> fetchFriends() async {
    isLoading.value = true;
    try {
      final responses = await Future.wait([
        api.get("api/v1/friend/friends-list/", authReq: true),
        api.get("api/v1/friend/block/list/", authReq: true),
      ]);

      final friendsRes = responses[0];
      final blockRes   = responses[1];

      // ----- Build blockedIds WITHOUT modifying `blocked` -----
      final blockedIds = <String>{};
      if (blockRes.statusCode == 200) {
        final body = jsonDecode(blockRes.body);
        final data = (body is Map && body['data'] is List) ? body['data'] as List : const [];
        blockedIds.addAll(_extractBlockedIdSet(data)); // use your existing helper
      }

      // ----- FRIENDS: normalize + filter by blockedIds -----
      if (friendsRes.statusCode == 200) {
        final body = jsonDecode(friendsRes.body);

        List raw = const [];
        if (body is Map) {
          if (body['data'] is List) {
            raw = body['data'] as List;
          } else if (body['data'] is Map && body['data']['friends'] is List) {
            raw = body['data']['friends'] as List;
          }
        }

        final normalized = <Map<String, dynamic>>[];
        for (final e in raw) {
          final norm = _normalizeFriend(e); // your helper
          if (norm != null) normalized.add(norm);
        }

        final filtered = normalized.where((f) {
          final id = f['id']?.toString();
          // If id missing, keep (fail-open)
          return id == null || !blockedIds.contains(id);
        }).toList();

        friends.assignAll(filtered);
      } else {
        friends.clear();
      }
    } catch (e) {
      debugPrint("fetchFriends error: $e");
      friends.clear();
    } finally {
      isLoading.value = false;
    }
  }


  /// Standalone blocked fetch (keeps same normalized shape as fetchFriends)
  Future<void> getBlockListId() async {
    isLoading.value = true;
    try {
      final res = await api.get("api/v1/friend/block/list/", authReq: true);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final data = (body is Map && body['data'] is List) ? body['data'] as List : const [];

        final normalized = <Map<String, dynamic>>[];
        for (final e in data) {
          final norm = _normalizeBlocked(e);
          if (norm != null) normalized.add(norm);
        }
        blocked.assignAll(normalized);
      } else {
        blocked.clear();
      }
    } catch (e) {
      debugPrint("fetchBlockList error: $e");
      blocked.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// ---- Helpers: normalize any incoming shape ----
  Map<String, dynamic>? _normalizeFriend(dynamic e) {
    if (e is! Map) return null;
    final m = Map<String, dynamic>.from(e);

    // try to find user node
    final user = (m['user'] is Map) ? m['user'] as Map : m;

    final id = (user['id'] ?? m['id'] ?? m['user_id'] ?? m['friend_id'])?.toString();
    if (id == null || id.isEmpty) return null;

    final fullName = (user['full_name'] ?? m['full_name'] ?? '').toString();
    final username = (user['username'] ?? m['username'] ?? '').toString();

    final pic = (user['profile_pic'] ??
        user['profile_picture'] ??
        user['avatar'] ??
        m['profile_pic'] ??
        m['avatar'])?.toString();

    return {
      'id': id,
      'full_name': fullName,
      'username' : username,
      'profile_pic': pic,
    };
  }

  Map<String, dynamic>? _normalizeBlocked(dynamic e) {
    // Shapes supported:
    // - 123
    // - "123"
    // - { blocked_user: 123 | "123" | { id, full_name, username, profile_pic } }
    // - { blocked_user_id, user_id, id, user: {...}, ... }
    if (e is int || e is String) {
      final id = e.toString();
      return {'blocked_user': id, 'full_name': '', 'username': '', 'profile_pic': null};
    }

    if (e is Map) {
      final m = Map<String, dynamic>.from(e);

      dynamic bu = m['blocked_user'] ?? m['blocked_user_id'] ?? m['user'] ?? m['id'] ?? m['user_id'];
      String? id;
      String fullName = '';
      String username = '';
      String? pic;

      if (bu is Map) {
        id = (bu['id'] ?? bu['user_id'])?.toString();
        fullName = (bu['full_name'] ?? '').toString();
        username = (bu['username'] ?? '').toString();
        pic = (bu['profile_pic'] ?? bu['profile_picture'] ?? bu['avatar'])?.toString();
      } else if (bu != null) {
        id = bu.toString();
      }

      if (id == null || id.isEmpty) return null;

      return {
        'blocked_user': id,
        'full_name': fullName,
        'username': username,
        'profile_pic': pic,
      };
    }

    return null;
  }



  Future<bool> reportUserApi({
    required int reportedUserId,
    required String reason,
    required String details,
  }) async {
    try {
      final res = await api.post(
        "api/v1/friend/report/",
        {
          "reported_user": reportedUserId,
          "reason": reason,
          "details": details,
        },
        authReq: true,
      );

      final ok = res.statusCode == 200 || res.statusCode == 201;
      if (ok) {
        customSnackBar("Success", "User reported");
      } else {
        customSnackBar("Error", "Could not submit report (${res.statusCode})");
      }
      return ok;
    } catch (e) {
      debugPrint("reportUserApi error: $e");
      customSnackBar("Network error", "Please try again.");
      return false;
    }
  }

  Future<void> fetchFollowers() async {
    final uid = userController.userInfo.value?.id;
    if (uid == null) return;

    isLoading.value = true;
    try {
      final res = await api.get("api/v1/friend/user/followers/$uid/", authReq: true);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        followers.assignAll(List<Map<String, dynamic>>.from(body['data'] ?? []));
      } else {
        followers.clear();
      }
    } catch (e) {
      debugPrint("fetchFollowers error: $e");
      followers.clear();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getFollowRequest() async {
    isLoading.value = true;
    try {
      final res = await api.get("api/v1/friend/follow-requests/pending/", authReq: true);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        followerRequest.assignAll(List<Map<String, dynamic>>.from(body['data'] ?? []));
      } else {
        followerRequest.clear();
      }
    } catch (e) {
      debugPrint("getFollowRequest error: $e");
      followerRequest.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// Build a Set of blocked user ids from a raw list that may contain:
  /// - int (user id)
  /// - String (user id)
  /// - Map with keys: blocked_user, blocked_user_id, user, id, etc.
  Set<String> _extractBlockedIdSet(List<dynamic> rawList) {
    final out = <String>{};
    for (final e in rawList) {
      if (e is int) {
        out.add(e.toString());
      } else if (e is String) {
        if (e.trim().isNotEmpty) out.add(e.trim());
      } else if (e is Map) {
        final m = e;
        final bu = m['blocked_user'];
        final idLike = m['blocked_user_id'] ?? m['user_id'] ?? m['id'];

        if (bu is int) {
          out.add(bu.toString());
        // ignore: curly_braces_in_flow_control_structures
        } else if (bu is String && bu.trim().isNotEmpty) out.add(bu.trim());
        else if (bu is Map) {
          final nested = (bu['id'] ?? bu['user_id'])?.toString();
          if (nested != null && nested.isNotEmpty) out.add(nested);
        } else if (idLike is int) {
          out.add(idLike.toString());
        } else if (idLike is String && idLike.trim().isNotEmpty) {
          out.add(idLike.trim());
        }
      }
    }
    return out;
  }

  Future<void> blockUser(int id) async {
    if (isActioning.value) return;
    isActioning.value = true;
    try {
      final res = await api.post(
        "api/v1/friend/block/",
        {'blocked_user': id},
        authReq: true,
      );

      if (res.statusCode == 200 || res.statusCode == 201) {
        customSnackBar("Blocked", "User has been blocked");
        await getBlockListId();
        await fetchFriends(); // re-filter friends list
      } else {
        debugPrint("blockUser failed: ${res.body}");
        customSnackBar("Error", "Failed to block user");
      }
    } catch (e) {
      debugPrint("blockUser error: $e");
      customSnackBar("Error", "Something went wrong");
    } finally {
      isActioning.value = false;
    }
  }

  Future<void> unblockUser(int id) async {
    if (isActioning.value) return;
    isActioning.value = true;
    try {
      final res = await api.customDelete(
        "api/v1/friend/block/",
        {'blocked_user': id},
        authReq: true,
      );

      if (res.statusCode == 200) {
        customSnackBar("Success", "User unblocked");
        await getBlockListId(); // refresh block list
        await fetchFriends();   // re-include user in friends if applicable
      } else {
        debugPrint("Unblock failed: ${res.body}");
        customSnackBar("Error", "Failed to unblock user");
      }
    } catch (e) {
      debugPrint("unblockUser error: $e");
      customSnackBar("Error", "Something went wrong");
    } finally {
      isActioning.value = false;
    }
  }

  Future<void> followBackUser(int userId) async {
    final res = await api.patch("follow-followback/$userId/", {}, authReq: true);
    if (res.statusCode == 200) {
      await fetchFollowers();
      customSnackBar("Success", "Followed back");
    } else {
      customSnackBar("Error", "Could not follow back");
    }
  }

  Future<bool> sendFollowRequest(String userId) async {
    final int receiverId = int.parse(userId);

    final alreadySent = followerRequest.any((req) => req['receiver_id'] == receiverId);
    if (alreadySent) {
      customSnackBar("Info", "Follow request already sent");
      return false;
    }

    if (isActioning.value) return false;
    isActioning.value = true;

    try {
      final res = await api.post(
        "api/v1/friend/follow/send/",
        {"receiver_id": receiverId},
        authReq: true,
      );

      if (res.statusCode == 200 || res.statusCode == 201) {
        customSnackBar("Success", "Follow request sent");
        await getFollowRequest();
        return true;
      } else {
        customSnackBar("Error", "Failed to send follow request");
        return false;
      }
    } catch (e) {
      debugPrint("sendFollowRequest error: $e");
      customSnackBar("Error", "Something went wrong. Please try again.");
      return false;
    } finally {
      isActioning.value = false;
    }
  }

  Future<void> acceptRequest(int followId) async =>
      _handleAction("api/v1/friend/follow-accept/$followId/", followId, actionLabel: "accepted");

  Future<void> rejectRequest(int followId) async =>
      _handleAction("api/v1/friend/follow-reject/$followId/", followId, actionLabel: "rejected");

  Future<void> _handleAction(String endpoint, int followId, {required String actionLabel}) async {
    if (isActioning.value) return;
    isActioning.value = true;
    try {
      final res = await api.patch(endpoint, {}, authReq: true);
      if (res.statusCode == 200) {
        followers.removeWhere((e) => e['follow_id'] == followId);
        followers.refresh();
        await getFollowRequest();
        customSnackBar("Success", "Follow request $actionLabel");
      } else {
        customSnackBar("Error", "Failed to $actionLabel the request");
      }
    } catch (e) {
      customSnackBar("Error", "Something went wrong. Please try again.");
    } finally {
      isActioning.value = false;
    }
  }

  String? getImageUrl(String? image) {
    if (image == null || image.isEmpty) return null;
    if (image.startsWith("https://") || image.startsWith("http://")) return image;

    final baseUrl = api.baseUrl.endsWith("/")
        ? api.baseUrl.substring(0, api.baseUrl.length - 1)
        : api.baseUrl;

    final path = image.startsWith("/") ? image : "/$image";
    return "$baseUrl$path";
  }

  // ----------------- Helpers -----------------

  /// Extract a friend/user id from different payload shapes.
  String? friendUserId(Map<String, dynamic> item) {
    final v = item['id'] ??
        item['user_id'] ??
        item['friend_id'] ??
        item['friend']?['id'] ??
        item['user']?['id'] ??
        item['profile']?['id'];
    return v?.toString();
  }

  /// Build a Set of blocked user ids from the blocked list.
  Set<String> blockedIdSetFrom(List<Map<String, dynamic>> list) {
    return list.map((b) {
      // could be an id OR a nested object
      final raw = b['blocked_user'];
      if (raw is Map<String, dynamic>) {
        return (raw['id'] ?? raw['user_id'])?.toString();
      }
      return raw?.toString();
    }).whereType<String>().toSet();
  }
}
