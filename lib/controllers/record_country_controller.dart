import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/services/api_service.dart';
import 'package:wanderlink/utils/show_snackbar.dart';

class RecordCountryController extends GetxController {
  var visited = false.obs;
  var livedHere = false.obs;
  var bucketList = false.obs;
  var favourite = false.obs;
  var images = <File>[].obs;
  var photosTitle = "".obs;

  final visitedCtrl = TextEditingController();

  final ApiService _apiService = ApiService();

  /// Submit to API
  Future<void> submitCountry(String selectedCountry) async {
    try {
      final Map<String, dynamic> data = {
        "country": selectedCountry,
        "visited": visited.value,
        "times_visited": visitedCtrl.value,
        "lived_here": livedHere.value,
        "bucket_list": bucketList.value,
        "favourite": favourite.value,
        "photos_title": photosTitle.value,
        "add_photos": images,
      };

      await _apiService.post(
        "api/v1/locations/my/travel-records/create/",
        data,
        isMultiPart: images.isNotEmpty,
        authReq: true,
      );

      customSnackBar("Success", "Country updated successfully ✅");
    } catch (e) {
      debugPrint("submitCountry error: $e");
    }
  }
}
