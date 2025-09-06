import 'dart:convert';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import 'package:wanderlink/services/api_service.dart';

class MyCountriesController extends GetxController {
  final api = ApiService();
  final UserController userController = Get.put(UserController());

  // Observables
  var visitedCountries = <String>[].obs;
  var bucketListCountries = <String>[].obs;
  var favoriteCountries = <String>[].obs;

  var isLoading = false.obs;

  Future<void> fetchTravelData() async {
    String id = userController.userInfo.value!.id.toString();
    try {
      isLoading.value = true;

      final response = await api.get("api/v1/locations/api/user/travel-stats/$id", authReq: true);
      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        final data = body['data']['travel_lists'];

        visitedCountries.value =
        List<String>.from(data['visited_countries'] ?? []);
        bucketListCountries.value =
        List<String>.from(data['bucket_list_countries'] ?? []);
        favoriteCountries.value =
        List<String>.from(data['favorite_countries'] ?? []);
      }
    } catch (e) {
      print("Error fetching travel data: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
