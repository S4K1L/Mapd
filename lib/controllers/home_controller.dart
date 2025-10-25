import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import 'package:wanderlink/services/api_service.dart';

class HomeController extends GetxController {
  final UserController userController = Get.put(UserController());
  // Loading state
  var isLoading = true.obs;

  // User details
  var fullName = "".obs;
  var email = "".obs;
  var countryFrom = RxnString();
  var livesIn = RxnString();

  // Travel summary
  var totalVisits = 0.obs;
  var livedInCount = 0.obs;
  var bucketListCount = 0.obs;
  var favoriteCount = 0.obs;

  // Travel stats
  var countriesVisited = 0.obs;
  var countriesTotal = 0.obs;
  var continentsVisited = 0.obs;
  var continentsTotal = 0.obs;
  var perContinent = <String, Map<String, dynamic>>{}.obs;

  // Travel lists
  var visitedCountries = <String>[].obs;
  var livedInCountries = <String>[].obs;
  var bucketListCountries = <String>[].obs;
  var favoriteCountries = <String>[].obs;
    var continents = <Map<String, dynamic>>[].obs; // reactive list


  /// Fetch travel stats from API
  Future<void> fetchTravelStats() async {
    String id = userController.userInfo.value!.id.toString();
    try {
      isLoading.value = true;
      final response = await getTravelStats(id);

      if (response['success'] == true && response['data'] != null) {
        final data = response['data'];

        // User details
        fullName.value = data['user_details']?['full_name'] ?? "";
        email.value = data['user_details']?['email'] ?? "";
        countryFrom.value = data['user_details']?['country_from'];
        livesIn.value = data['user_details']?['lives_in'];

        // Travel summary
        totalVisits.value = data['travel_summary']?['total_visits'] ?? 0;
        livedInCount.value = data['travel_summary']?['lived_in_count'] ?? 0;
        bucketListCount.value = data['travel_summary']?['bucket_list_count'] ?? 0;
        favoriteCount.value = data['travel_summary']?['favorite_count'] ?? 0;

        // Countries & continents
        countriesVisited.value = data['countries']?['visited'] ?? 0;
        countriesTotal.value = data['countries']?['total'] ?? 0;
        continentsVisited.value = data['continents']?['visited'] ?? 0;
        continentsTotal.value = data['continents']?['total'] ?? 0;

        // Per continent stats
        if (data['per_continent'] != null) {
          perContinent.clear();
          (data['per_continent'] as Map<String, dynamic>).forEach((key, value) {
            perContinent[key] = Map<String, dynamic>.from(value);
          });
        }

        // Travel lists
        visitedCountries.value =
        List<String>.from(data['travel_lists']?['visited_countries'] ?? []);
        livedInCountries.value =
        List<String>.from(data['travel_lists']?['lived_in_countries'] ?? []);
        bucketListCountries.value =
        List<String>.from(data['travel_lists']?['bucket_list_countries'] ?? []);
        favoriteCountries.value =
        List<String>.from(data['travel_lists']?['favorite_countries'] ?? []);
      }
    } catch (e) {
      debugPrint("❗ fetchTravelStats Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// API call to get travel stats
  static Future<Map<String, dynamic>> getTravelStats(String id) async {
    try {
      final api = ApiService();
      final response =
      await api.get("api/v1/locations/api/user/travel-stats/$id", authReq: true);

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception(
            "Failed to fetch travel stats. Status code: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("❗ getTravelStats Error: $e");
      rethrow;
    }
  }
  Future<void> fetchContinents() async {
    try {
      final api = ApiService();
      final response = await api.get("api/v1/locations/all-continents/", authReq: true);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data["success"] == true && data["data"] != null) {
          continents.assignAll(List<Map<String, dynamic>>.from(data["data"]));
        }
      } else {
        throw Exception("Failed to load continents: ${response.statusCode}");
      }
    } catch (e) {
      print("❗ Error fetching continents: $e");
    }
  }
  
}
