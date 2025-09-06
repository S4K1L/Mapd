import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import 'package:wanderlink/services/api_service.dart';
import 'package:wanderlink/utils/show_snackbar.dart';

class FriendsController extends GetxController {
  final api = ApiService();

  final UserController userController = Get.put(UserController());
  var isLoading = false.obs;
  var friends = <dynamic>[].obs;
  var followers = <dynamic>[].obs;
  var blocked = <dynamic>[].obs;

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
        followers.value = body['data'];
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
    final res = await api.post("api/v1/friend/follow/", {"user_id": userId}, authReq: true);
    if (res.statusCode == 200) {
      fetchFollowers(); // refresh list
      Get.snackbar("Success", "Followed back");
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
