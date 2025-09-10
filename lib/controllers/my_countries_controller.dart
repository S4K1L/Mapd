import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/services/api_service.dart';
import '../models/travel_model.dart';

class MyCountriesController extends GetxController {
  final api = ApiService();

  // Observables
  var travelLists = Rxn<TravelLists>();
  var isLoading = false.obs;

  Future<void> fetchTravelData(String id) async {
    try {
      isLoading.value = true;

      final response = await api.get(
        "api/v1/locations/api/user/travel-stats/$id",
        authReq: true,
      );
      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        final data = body['data']['travel_lists'];
        travelLists.value = TravelLists.fromJson(data);
      }
    } catch (e) {
      debugPrint("Error fetching travel data: $e");
      travelLists.value = null;
    } finally {
      isLoading.value = false;
    }
  }

  // Convenience getters
  List<String> get visitedCountries => travelLists.value?.visitedCountries ?? [];
  List<String> get bucketListCountries => travelLists.value?.bucketListCountries ?? [];
  List<String> get favoriteCountries => travelLists.value?.favoriteCountries ?? [];
}
