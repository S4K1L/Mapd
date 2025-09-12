// lib/controllers/public_user_controller.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:wanderlink/services/api_service.dart';

import '../utils/show_snackbar.dart';

class PublicUserController extends GetxController {
  final api = ApiService();

  // state
  final isLoading = false.obs;
  final success = false.obs;
  final isActioning = false.obs;

  final travelStatsAccessible = true.obs;

  // core user
  final user = Rxn<Map<String, dynamic>>();

  // travel stats + photos
  final visitedCountries = <String>[].obs;
  final bucketListCountries = <String>[].obs;
  final favoriteCountries = <String>[].obs;
  final livedInCountries = <String>[].obs;

  final countriesVisited = 0.obs;
  final countriesTotal = 0.obs;
  final continentsVisited = 0.obs;
  final continentsTotal = 0.obs;

  final followersCount = 0.obs;
  final followingCount = 0.obs;

  final fromCountryCode = RxnString();
  final livesInCountryCode = RxnString();
  final fromCountryName = RxnString();
  final livesInCountryName = RxnString();

  final photos = <Map<String, dynamic>>[].obs;

  // suggestions (optional use)
  final users = <Map<String, dynamic>>[].obs;

  Future<void> loadAll(String userId) async {
    isLoading.value = true;
    try {
      // Reset lock until we know
      travelStatsAccessible.value = true;

      // 1) profile
      final res = await api.get("api/v1/accounts/user/$userId/", authReq: true);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final data = Map<String, dynamic>.from(body['data']?['user'] ?? {});
        user.value = data;

        followersCount.value = data['followers_count'] ?? 0;
        followingCount.value = data['following_count'] ?? 0;

        fromCountryCode.value = data['country']?.toString();
        livesInCountryCode.value = data['lives_in']?.toString();

        fromCountryName.value = await getCountryByCode(fromCountryCode.value ?? "") ?? "";
        livesInCountryName.value = await getCountryByCode(livesInCountryCode.value ?? "") ?? "";

        final lists = data['travel_lists'] ?? {};
        visitedCountries.assignAll(List<String>.from(lists['visited_countries'] ?? []));
        bucketListCountries.assignAll(List<String>.from(lists['bucket_list_countries'] ?? []));
        favoriteCountries.assignAll(List<String>.from(lists['favorite_countries'] ?? []));
        livedInCountries.assignAll(List<String>.from(lists['lived_in_countries'] ?? []));
      } else {
        user.value = null;
        _clearTravelData();
      }

      // 2) stats (sets travelStatsAccessible)
      await fetchTravelStats(userId);

      // 3) photos
      await _fetchTravelPhotos(userId);
    } catch (e) {
      debugPrint("PublicUserController loadAll error: $e");
      user.value = null;
      _clearTravelData();
      travelStatsAccessible.value = false; // conservative fallback
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchTravelStats(String userId) async {
    try {
      final response = await api.get(
        "api/v1/locations/api/user/travel-stats/$userId",
        authReq: true,
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['success'] == true && body['data'] != null) {
          final data = body['data'] as Map<String, dynamic>;

          final travelLists = data['travel_lists'] ?? {};
          visitedCountries.assignAll(List<String>.from(travelLists['visited_countries'] ?? []));
          bucketListCountries.assignAll(List<String>.from(travelLists['bucket_list_countries'] ?? []));
          favoriteCountries.assignAll(List<String>.from(travelLists['favorite_countries'] ?? []));
          livedInCountries.assignAll(List<String>.from(travelLists['lived_in_countries'] ?? []));

          final countries = data['countries'] ?? {};
          countriesVisited.value = countries['visited'] ?? 0;
          countriesTotal.value = countries['total'] ?? 0;

          final continents = data['continents'] ?? {};
          continentsVisited.value = continents['visited'] ?? 0;
          continentsTotal.value = continents['total'] ?? 0;

          final userDetails = data['user_details'] ?? {};
          fromCountryName.value = userDetails['country_from']?.toString() ?? fromCountryName.value;
          livesInCountryName.value = userDetails['lives_in']?.toString() ?? livesInCountryName.value;

          // ✅ accessible
          travelStatsAccessible.value = true;
          return;
        }
      }

      // ❌ non-200 or invalid response
      travelStatsAccessible.value = false;
    } catch (e) {
      debugPrint("fetchTravelStats error: $e");
      travelStatsAccessible.value = false;
    }
  }

  Future<void> _fetchTravelPhotos(String userId) async {
    try {
      final res = await api.get(
        "api/v1/locations/feed/global/",
        authReq: true,
      );

      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final List recs = body['data'] ?? [];

        final out = <Map<String, dynamic>>[];

        for (final r in recs) {
          if (r['user_id'].toString() == userId) {
            out.add({
              'user_id': r['user_id'],
              'username': r['username'],
              'profile_pic': r['profile_pic'],
              'url': r['image'],
              'title': r['title'],
              'upload_date': r['upload_date'],
            });
          }
        }

        photos
          ..clear()
          ..assignAll(out);
      } else {
        photos.clear();
      }
    } catch (e) {
      debugPrint("_fetchTravelPhotos error: $e");
      photos.clear();
    }
  }

  Future<bool> createThread(int userId) async {
    if (isActioning.value) return false;
    isActioning.value = true;

    try {
      final res = await api.post(
        "api/v1/chat/threads/",
        {"other_user_id": userId},
        authReq: true,
      );
      if (res.statusCode == 201 || res.statusCode == 200) {
        customSnackBar("Added to Messages", "New chat created. Say hi 👋");
        return true;
      }

      return false;
    } catch (e) {
      debugPrint("error: $e");
      customSnackBar("Network error", "Something went wrong. Please try again.");
      return false;
    } finally {
      isActioning.value = false;
    }
  }

  Future<String?> getCountryByCode(String code) async {
    if (code.isEmpty) return null;
    try {
      final res =
      await api.get("api/v1/locations/countries/$code/", authReq: false);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        if (body['success'] == true) {
          return body['data']['country_name'] as String;
        }
      }
      return null;
    } catch (e) {
      debugPrint("getCountryByCode error: $e");
      return null;
    }
  }

  String? avatarUrl([Map<String, dynamic>? u]) {
    final userMap = u ?? user.value;
    final p = (userMap?['profile_pic'] ?? '').toString();
    if (p.isEmpty) return null;
    if (p.startsWith("http")) return p;
    final base = _baseUrl();
    final fixed = p.startsWith('/') ? p : '/$p';
    return "$base$fixed";
  }

  void _clearTravelData() {
    visitedCountries.clear();
    bucketListCountries.clear();
    favoriteCountries.clear();
    livedInCountries.clear();
    countriesVisited.value = 0;
    countriesTotal.value = 0;
    continentsVisited.value = 0;
    continentsTotal.value = 0;
    followersCount.value = 0;
    followingCount.value = 0;
  }

  String _baseUrl() {
    final base = api.baseUrl;
    return base.endsWith('/') ? base.substring(0, base.length - 1) : base;
  }
}
