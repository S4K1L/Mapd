// lib/controllers/leaderboard_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/services/api_service.dart';

enum LeaderboardSource { global, friends }

class LeaderboardController extends GetxController {
  final api = ApiService();

  /// state
  final isLoading = false.obs;
  final source = LeaderboardSource.global.obs;

  /// data
  final globalEntries  = <Map<String, dynamic>>[].obs;
  final friendsEntries = <Map<String, dynamic>>[].obs;

  /// convenience getter for UI
  List<Map<String, dynamic>> get entries =>
      source.value == LeaderboardSource.global ? globalEntries : friendsEntries;

  @override
  void onInit() {
    super.onInit();
    fetchGlobalLeaderboard();
    fetchFriendsLeaderboard();
  }

  void setSource(LeaderboardSource s) {
    source.value = s;
  }

  Future<void> refreshCurrent() async {
    if (source.value == LeaderboardSource.global) {
      await fetchGlobalLeaderboard();
    } else {
      await fetchFriendsLeaderboard();
    }
  }

  Future<void> fetchGlobalLeaderboard() async {
    await _fetchInto("api/v1/leaderboard/global/", globalEntries,
        key: "global_leaderboard");
  }

  Future<void> fetchFriendsLeaderboard() async {
    await _fetchInto("api/v1/leaderboard/friends/", friendsEntries,
        key: "friends_leaderboard");
  }

  Future<void> _fetchInto(
      String endpoint,
      RxList<Map<String, dynamic>> target, {
        required String key,
      }) async {
    isLoading.value = true;
    try {
      final res = await api.get(endpoint, authReq: true);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);

        // The API nests the list inside data.{key}
        final List list = body['data']?[key] ?? [];

        target.assignAll(List<Map<String, dynamic>>.from(list));
      } else {
        target.clear();
      }
    } catch (_) {
      target.clear();
    } finally {
      isLoading.value = false;
    }
  }

  // ----------------- Helpers -----------------
  String? getImageUrl(dynamic path) {
    if (path == null) return null;
    final p = path.toString();
    if (p.isEmpty) return null;
    if (p.startsWith("http://") || p.startsWith("https://")) return p;

    final base = api.baseUrl.endsWith('/')
        ? api.baseUrl.substring(0, api.baseUrl.length - 1)
        : api.baseUrl;
    final fixed = p.startsWith('/') ? p : '/$p';
    return "$base$fixed";
  }

  Future<bool?> getUserPublicProfile(String userId) async {
    try {
      final api = ApiService();
      final response =
      await api.get("api/v1/accounts/user/$userId/", authReq: true);

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final user = body['data']?['user'];
        debugPrint("public_profile ====> ${user?['public_profile']}");
        return user?['public_profile'] as bool?;
      } else {
        debugPrint(
            "❌ Failed to fetch user data. Status: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      debugPrint("❗ getUserPublicProfile Error: $e");
      return null;
    }
  }


  String displayName(Map<String, dynamic> item) {
    final fullName = (item['full_name'] ?? "").toString().trim();
    final username = (item['username'] ?? "").toString().trim();
    final name = fullName.isNotEmpty ? fullName : username;
    return name.isNotEmpty ? name : "Name";
  }

  String progressFraction(Map<String, dynamic> item) {
    final score = _toInt(item['score'] ?? 0);
    final total = _toInt(item['total'] ?? 195);
    return "$score/$total";
  }

  String progressPercent(Map<String, dynamic> item) {
    final percent = _toDouble(item['percentage'] ?? -1);
    if (percent >= 0) return "${percent.toStringAsFixed(0)}%";

    final score = _toInt(item['score'] ?? 0);
    final total = _toInt(item['total'] ?? 195);
    if (total <= 0) return "0%";
    return "${((score / total) * 100).toStringAsFixed(0)}%";
  }

  int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is double) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  double _toDouble(dynamic v) {
    if (v is double) return v;
    if (v is int) return v.toDouble();
    return double.tryParse(v.toString()) ?? -1;
  }
}
