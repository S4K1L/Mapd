import 'dart:convert';
import 'package:get/get.dart';
import 'package:wanderlink/services/api_service.dart';

class FriendsController extends GetxController {
  final api = ApiService();

  var isLoading = false.obs;
  var friends = <dynamic>[].obs;
  var followers = <dynamic>[].obs;
  var blocked = <dynamic>[].obs;

  Future<void> fetchFriends() async {
    isLoading.value = true;
    try {
      final res = await api.get("api/v1/friend/user/following/1/", authReq: true);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        friends.value = body['data'];
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchFollowers() async {
    isLoading.value = true;
    try {
      final res = await api.get("api/v1/friend/user/followers/15/", authReq: true);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        followers.value = body['data'];
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchBlocked() async {
    isLoading.value = true;
    try {
      final res = await api.get("api/v1/friend/block/list/", authReq: true);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        blocked.value = body['data'];
      }
    } finally {
      isLoading.value = false;
    }
  }

  String? getImageUrl(String? image) {
    if (image == null || image.isEmpty) return null;

    final baseUrl = api.baseUrl.endsWith("/")
        ? api.baseUrl.substring(0, api.baseUrl.length - 1)
        : api.baseUrl;

    final path = image.startsWith("/")
        ? image
        : "/$image";

    return "$baseUrl$path";
  }


}
