import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import '../models/photo_model.dart';
import '../services/api_service.dart';
import '../utils/show_snackbar.dart';

class RecordCountryController extends GetxController {
  final UserController userController = Get.put(UserController());
  final visited = false.obs;
  final livedHere = false.obs;
  final bucketList = false.obs;
  final favourite = false.obs;

  /// 3 slots max
  final photos = <PhotoMeta?>[null, null, null].obs;

  final RxBool isLoading = false.obs;

  final visitedCtrl = TextEditingController();

  final ApiService _api = ApiService();

  void setPhoto(int index, PhotoMeta meta) {
    if (index < 0 || index > 2) return;
    photos[index] = meta;
    photos.refresh();
  }

  void removePhoto(int index) {
    if (index < 0 || index > 2) return;
    photos[index] = null;
    photos.refresh();
  }

  Future<void> submitCountry(String selectedCountry) async {
    isLoading.value = true;
    try {
      // base fields
      final data = <String, dynamic>{
        "country": selectedCountry,
        "visited": visited.value,
        "times_visited": int.tryParse(visitedCtrl.text.trim()).toString(),
        "lived_here": livedHere.value,
        "bucket_list": bucketList.value,
        "favourite": favourite.value,
        // photo fields added below
      };

      // Map photos to add_photo_i / add_title_i / add_date_i
      for (int i = 0; i < 3; i++) {
        final slot = photos[i];
        final idx = i + 1;
        if (slot != null) {
          data["add_photo_$idx"] = slot.file;        // File
          data["add_title_$idx"] = slot.title;       // Text
          data["add_date_$idx"] = slot.yearMonth;    // "YYYY-MM"
        }
      }

      await _api.customPost(
        "api/v1/locations/my/travel-records/create/",
        data,
        isMultiPart: true,
        authReq: true,
      );
      isLoading.value = false;
      userController.userInfo.refresh();
    } catch (e) {
      isLoading.value = false;
      debugPrint("submitCountry error: $e");
    }
  }

Future<void> submitCountries(List<String> selectedCountries) async {
  isLoading.value = true;

  try {
    // Iterate through the list of selected countries
    for (String country in selectedCountries) {
      // Call the submitCountry function for each country
      await addCountry(country);
    }

    // Once all countries have been submitted, set loading state to false
    isLoading.value = false;
    userController.userInfo.refresh(); // Refresh user info after all submissions
  } catch (e) {
    isLoading.value = false;
    debugPrint("submitCountries error: $e");
  }
}

Future<void> addCountry(String selectedCountry) async {
  try {
    // base fields
    final data = <String, dynamic>{
      "country": selectedCountry,
      "visited": visited.value,
      "times_visited": int.tryParse(visitedCtrl.text.trim()).toString(),
      "lived_here": livedHere.value,
      "bucket_list": bucketList.value,
      "favourite": favourite.value,
      // photo fields added below
    };

    // Map photos to add_photo_i / add_title_i / add_date_i
    for (int i = 0; i < 3; i++) {
      final slot = photos[i];
      final idx = i + 1;
      if (slot != null) {
        data["add_photo_$idx"] = slot.file;        // File
        data["add_title_$idx"] = slot.title;       // Text
        data["add_date_$idx"] = slot.yearMonth;    // "YYYY-MM"
      }
    }

    // Send the data to the API
    await _api.customPost(
      "api/v1/locations/my/travel-records/create/",
      data,
      isMultiPart: true,
      authReq: true,
    );
  } catch (e) {
    debugPrint("submitCountry error: $e");
    rethrow; // Re-throw error to propagate to submitCountries
  }
}


}
