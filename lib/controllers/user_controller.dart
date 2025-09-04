import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:wanderlink/utils/handle_error_response.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class UserController extends GetxController {
  final userInfo = Rxn<User>();
  final api = ApiService();
  final RxnString privacyPolicy = RxnString();
  final RxInt unreadNotifications = RxInt(0);
  final notificationRefreshTime = Duration(minutes: 10);

  RxBool isLoading = RxBool(false);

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

}