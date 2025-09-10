import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import 'package:wanderlink/services/api_service.dart';
import 'package:wanderlink/utils/show_snackbar.dart';

class FriendsAndFollowersController extends GetxController {
  final api = ApiService();

  final UserController userController = Get.put(UserController());
  var isLoading = false.obs;
  final isActioning = false.obs;
  final followerRequest = <Map<String, dynamic>>[].obs;
  var friends = <dynamic>[].obs;
  var followers = <dynamic>[].obs;
  var blocked = <dynamic>[].obs;

  @override
  void onInit() {
    super.onInit();
    getFollowRequest();
  }

  Future<void> fetchFriends() async {
    String id = userController.userInfo.value!.id.toString();
    isLoading.value = true;
    try {
      final res = await api.get("api/v1/friend/user/following/$id/", authReq: true);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        friends.value = body['data'];
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchFollowers() async {
    String id = userController.userInfo.value!.id.toString();
    isLoading.value = true;
    try {
      final res = await api.get("api/v1/friend/user/followers/$id/", authReq: true);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        // make sure it's a List<Map<String,dynamic>>
        followers.assignAll(List<Map<String, dynamic>>.from(body['data'] ?? []));
      }else{
        followers.clear();
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getFollowRequest() async {
    isLoading.value = true;
    try {
      final res = await api.get(
        "api/v1/friend/follow-requests/pending/",
        authReq: true,
      );
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        // make sure it's a List<Map<String,dynamic>>
        followerRequest.assignAll(List<Map<String, dynamic>>.from(body['data'] ?? []));
      } else {
        followerRequest.clear();
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch all blocked users
  Future<void> getBlockListId() async {
    isLoading.value = true;
    try {
      final res = await api.get("api/v1/friend/block/list/", authReq: true);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);

        if (body['success'] == true && body['data'] is List) {
          blocked.value = List<Map<String, dynamic>>.from(body['data']);
        } else {
          blocked.clear();
        }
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

  Future<void> blockUser(int id) async {
    isLoading.value = true;
    try {
      final res = await api.post("api/v1/friend/block/", {
        'blocked_user' : id
      }, authReq: true);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);

        if (body['success'] == true && body['data'] is List) {
          blocked.value = List<Map<String, dynamic>>.from(body['data']);
        } else {
          blocked.clear();
        }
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

  Future<void> unblockUser(int id) async {
    isLoading.value = true;
    try {
      final res = await api.customDelete("api/v1/friend/block/", {
        'blocked_user': id,
      }, authReq: true);

      if (res.statusCode == 200) {
        customSnackBar("Success", "User unblocked");
        getBlockListId(); // Refresh the block list
      } else {
        // Handle any other response (like no data found)
        debugPrint("Unblock failed: ${res.body}");
        blocked.clear();
        customSnackBar("Error", "Failed to unblock user");
      }
    } catch (e) {
      debugPrint("fetchBlockList error: $e");
      blocked.clear();
      customSnackBar("Error", "Something went wrong");
    } finally {
      isLoading.value = false;
    }
  }



  Future<void> unfriendUser(int userId) async {
    final res = await api.post("api/v1/friend/unfriend/", {"user_id": userId}, authReq: true);
    if (res.statusCode == 200) {
      fetchFriends(); // refresh list
      Get.snackbar("Success", "User unfriended");
    }
  }

  Future<void> followBackUser(int userId) async {
    final res = await api.patch("follow-followback/$userId/",{},authReq: true);
    if (res.statusCode == 200) {
      fetchFollowers();
      Get.snackbar("Success", "Followed back");
    }
  }


  Future<bool> sendFollowRequest(String userId) async {
    final int receiverId = int.parse(userId);

    // Check if a request is already pending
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

      final ok = res.statusCode == 200 || res.statusCode == 201;
      String? serverMsg;
      try {
        serverMsg = jsonDecode(res.body)['message']?.toString();
      } catch (_) {}

      if (ok) {
        customSnackBar("Success", serverMsg ?? "Follow request sent");
        await getFollowRequest(); // refresh pending requests
        return true;
      } else {
        customSnackBar("Error", serverMsg ?? "Failed to send follow request");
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



  Future<void> acceptRequest(int followId) async {
    await _handleAction("api/v1/friend/follow-accept/$followId/", followId, actionLabel: "accepted");
  }

  Future<void> rejectRequest(int followId) async {
    await _handleAction("api/v1/friend/follow-reject/$followId/", followId, actionLabel: "rejected");
  }

  Future<void> _handleAction(String endpoint, int followId, {required String actionLabel}) async {
    if (isActioning.value) return;
    isActioning.value = true;
    try {
      final res = await api.patch(endpoint, {}, authReq: true);

      final ok = res.statusCode == 200;
      String? serverMsg;
      try {
        serverMsg = jsonDecode(res.body)['message']?.toString();
      } catch (_) {}

      if (ok) {
        // Optimistic remove so UI updates instantly
        followers.removeWhere((e) => e['follow_id'] == followId);
        followers.refresh();

        // Optional: refetch to stay perfectly in sync with backend
        await getFollowRequest();

        customSnackBar("Success", serverMsg ?? "Follow request $actionLabel");
      } else {
        customSnackBar("Error", serverMsg ?? "Failed to $actionLabel the request");
      }
    } catch (e) {
      customSnackBar("Error", "Something went wrong. Please try again.");
    } finally {
      isActioning.value = false;
    }
  }



  String? getImageUrl(String? image) {
    if (image == null || image.isEmpty) return null;

    // If the image URL already starts with 'https', return it as is
    if (image.startsWith("https://") || image.startsWith("http://")) return image;

    final baseUrl = api.baseUrl.endsWith("/")
        ? api.baseUrl.substring(0, api.baseUrl.length - 1)
        : api.baseUrl;

    final path = image.startsWith("/")
        ? image
        : "/$image";

    return "$baseUrl$path";
  }



}
