import 'dart:async';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/home_controller.dart';
import 'package:wanderlink/utils/handle_error_response.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class UserController extends GetxController {
  final userInfo = Rxn<User>();
  final api = ApiService();
  final controller = Get.find<HomeController>();
  final photos = <Map<String, dynamic>>[].obs;
  final userPhotos = <Map<String, dynamic>>[].obs;
  // final visitedCountries = <Map<String, dynamic>>[].obs;
  final RxnString privacyPolicy = RxnString();
  final Rxn<List<String>> visitedCountries = Rxn<List<String>>();
  final RxInt unreadNotifications = RxInt(0);
  final notificationRefreshTime = Duration(minutes: 10);
  RxBool isLoading = RxBool(false);

  /// reactive country names
  final fromCountryName = RxnString();
  final livedInCountryName = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchAllPhotos();
  }


   Future<void> getTravelStatsAndStoreVisitedCountries(String id) async {
    try {
      final data = await controller.getTravelStats(id);

      // Safely assign the visited_countries list from the API response
      visitedCountries.value = List<String>.from(
        data['data']['travel_lists']['visited_countries'] ?? [],
      );

      debugPrint("Visited Countries: ${visitedCountries.value}");

    } catch (e) {
      debugPrint('Error fetching travel stats: $e');
    }
  }

Future<String> getInfo() async {
  isLoading.value = true;
  try {
    final response = await api.get(
      "api/v1/accounts/update-profile/",
      authReq: true,
    );
    var body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final userData = body['data']['user'];
      userInfo.value = User.fromJson(userData);

      // Fetch country names immediately after loading user
      _loadCountryNames();
      getTravelStatsAndStoreVisitedCountries(userInfo.value!.id.toString());

      // // Safely assign the visited_countries list
      // visitedCountries.value = List<String>.from(
      //   body['data']['user']['travel_lists']['visited_countries'] ?? [],
      // );

      isLoading.value = false;
      return "success";
    } else {
      isLoading.value = false;
      return body['message'] ?? "Connection Error";
    }
  } catch (e) {
    isLoading.value = false;
    return "Unexpected error: ${e.toString()}";
  }
}


  Future<void> fetchTravelPhotos(String userId) async {
    try {
      final res = await api.get("api/v1/locations/feed/global/", authReq: true);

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

        userPhotos
          ..clear()
          ..assignAll(out);
      } else {
        userPhotos.clear();
      }
    } catch (e) {
      debugPrint("_fetchTravelPhotos error: $e");
      userPhotos.clear();
    }
  }

  /// Load country names based on current user info
  Future<void> _loadCountryNames() async {
    if (userInfo.value == null) return;

    final from = await getCountryByCode(userInfo.value!.country);
    final lived = await getCountryByCode(userInfo.value!.livesIn);

    fromCountryName.value = from;
    livedInCountryName.value = lived;
  }

  Future<String?> getCountryByCode(String countryCode) async {
    try {
      final response = await api.get(
        "api/v1/locations/countries/$countryCode/",
        authReq: false,
      );
      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        return body['data']['country_name'] as String;
      } else {
        Get.snackbar("Error", body['message'] ?? "Connection Error");
        return null;
      }
    } catch (e) {
      debugPrint("getCountryByCode error: $e");
      return null;
    }
  }

  Future<String> getAllData(String endPoint) async {
    isLoading.value = true;
    try {
      final response = await api.get(
        "api/v1/privacy_policy/$endPoint",
        authReq: true,
      );
      var body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final description = body['data']['description'];
        isLoading.value = false;
        return description;
      } else {
        isLoading.value = false;
        handleErrorResponse(response.body);
        return body['message'] ?? "Connection Error";
      }
    } catch (e) {
      isLoading.value = false;
      return "Unexpected error: ${e.toString()}";
    }
  }

  void setInfo(Map<String, dynamic>? json) {
    if (json != null) {
      userInfo.value = User.fromJson(json);

      // refresh countries when user is updated
      _loadCountryNames();
    }
  }

  Future<String> updateInfo(Map<String, dynamic> data) async {
    isLoading.value = true;
    try {
      final response = await api.put(
        "api/v1/accounts/update-profile/",
        data,
        authReq: true,
      );

      if (response.statusCode == 200) {
        setInfo(jsonDecode(response.body)['data']);
        isLoading.value = false;
        return "success";
      } else {
        isLoading.value = false;
        handleErrorResponse(response.body);
        return jsonDecode(response.body)['message'] ?? "Connection Error";
      }
    } catch (e) {
      isLoading.value = false;
      return "Unexpected error: ${e.toString()}";
    }
  }

  Future<String> sendForm(Map<String, dynamic> data) async {
    isLoading.value = true;
    try {
      final response = await api.post(
        "api/v1/privacy_policy/contact-form/",
        data,
        authReq: true,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        isLoading.value = false;
        return "success";
      } else {
        isLoading.value = false;
        handleErrorResponse(response.body);
        return jsonDecode(response.body)['message'] ?? "Connection Error";
      }
    } catch (e) {
      isLoading.value = false;
      return "Unexpected error: ${e.toString()}";
    }
  }

  Future<String> changePassword(
    String oldPass,
    String newPass,
    String conPass,
  ) async {
    isLoading.value = true;
    try {
      final response = await api.post("api/v1/accounts/reset-password/", {
        "new_password": newPass,
        "confirm_password": conPass,
      }, authReq: true);

      if (response.statusCode == 200) {
        isLoading.value = false;
        return "success";
      } else {
        isLoading.value = false;
        return jsonDecode(response.body)['message'] ?? "Connection Error";
      }
    } catch (e) {
      isLoading.value = false;
      return "Unexpected error: ${e.toString()}";
    }
  }

  String? getImageUrl() {
    if (userInfo.value == null || userInfo.value!.profilePic.isEmpty) {
      return null;
    }

    final baseUrl = api.baseUrl.endsWith("/")
        ? api.baseUrl.substring(0, api.baseUrl.length - 1)
        : api.baseUrl;

    final path = userInfo.value!.profilePic.startsWith("/")
        ? userInfo.value!.profilePic
        : "/${userInfo.value!.profilePic}";

    return "$baseUrl$path";
  }

  String _fullUrl(String path) {
    // Normalize base URL and path
    final base = api.baseUrl.endsWith('/')
        ? api.baseUrl.substring(0, api.baseUrl.length - 1)
        : api.baseUrl;
    final p = path.startsWith('/') ? path : '/$path';
    return '$base$p';
  }

  Future<void> fetchAllPhotos() async {
    isLoading.value = true;
    try {
      final res = await api.get(
        "api/v1/locations/travel-records/",
        authReq: true,
      );
      if (res.statusCode != 200) {
        photos.clear();
        return;
      }
      final body = jsonDecode(res.body);
      final List<dynamic> records = body['data'] ?? [];

      final out = <Map<String, dynamic>>[];
      for (final rec in records) {
        final int recordId = rec['id'] as int;
        final String country = (rec['country'] ?? '').toString();
        final List<dynamic> recPhotos = rec['photos'] ?? [];
        for (final ph in recPhotos) {
          final String raw = (ph['image'] ?? '').toString();
          if (raw.isEmpty) continue;
          out.add({
            'id': ph['id'],
            'recordId': recordId,
            'country': country,
            'url': _fullUrl(raw),
            'title': (ph['title'] ?? '').toString(),
            'month': ph['month'] ?? 0,
            'year': ph['year'] ?? 0,
          });
        }
      }

      photos.assignAll(out);
    } finally {
      isLoading.value = false;
    }
  }
}
