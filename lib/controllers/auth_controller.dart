import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/shared_prefs_service.dart';
import '../utils/handle_error_response.dart';
import '../utils/show_snackbar.dart';
import '../views/screens/auth/login.dart';

class AuthController extends GetxController {
  RxBool isLoggedIn = RxBool(false);
  final api = ApiService();
  final user = Rxn<User>();

  final UserController controller = Get.put(UserController());

  // Controller for email input
  final emailController = TextEditingController();

  // Observable for email error message (empty means no error)
  final emailError = ''.obs;

  // Simple email regex pattern for validation
  final RegExp emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");

  final RxBool isLoading = false.obs;

  // Validate email, returns true if valid
  bool validateEmail() {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      emailError.value = 'Email cannot be empty';
      return false;
    } else if (!emailRegex.hasMatch(email)) {
      emailError.value = 'Please enter a valid email';
      return false;
    }

    emailError.value = '';
    return true;
  }

  Future<String> login(
    String email,
    String password, {
    bool rememberMe = true,
  }) async {
    isLoading.value = true;
    try {
      final response = await api.post("api/v1/accounts/login/", {
        "email": email.trim(),
        "password": password.trim(),
      });
      var body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        user.value = User.fromJson(body['data']);
        controller.setInfo(body['data']);
        if (rememberMe) {
          setToken(body['access_token']);
        }
        isLoading.value = false;

        return "success";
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

  Future<String> signup(
    String email,
    String password,
    String confirmPassword,
  ) async {
    isLoading.value = true;

    try {
      final response = await api.post("api/v1/accounts/signup/", {
        "email": email.trim(),
        "password": password.trim(),
        "confirm_password": confirmPassword.trim(),
      });
      var body = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        setToken(body['access_token']);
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

  Future<String> sendOtp(String email) async {
    isLoading.value = true;

    try {
      final response = await api.post("api/v1/accounts/forget-password/", {
        "email": email.trim(),
      });

      if (response.statusCode == 200) {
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

  Future<String> verifyEmail(String code) async {
    isLoading.value = true;
    try {
      final response = await api.post("api/v1/accounts/verify/pass/otp/", {
        "otp": code.trim(),
      }, authReq: true);
      var body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        setToken(body['access_token']);
        await Get.find<UserController>().getInfo();
        isLoading.value = false;
        return "success";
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

  Future<String> resetPassword(String pass, String conPass) async {
    try {
      final response = await api.post("api/v1/accounts/reset-password/", {
        "new_password": pass.trim(),
        "confirm_password": conPass.trim(),
      }, authReq: true);
      var body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return "success";
      } else {
        handleErrorResponse(response.body);
        return body['message'] ?? "Connection Error";
      }
    } catch (e) {
      return "Unexpected error: ${e.toString()}";
    }
  }

  Future<bool> previouslyLoggedIn() async {
    String? token = await SharedPrefsService.get('token');
    if (token != null) {
      debugPrint('🔍 Token found. Fetching user info...');
      final message = await controller.getInfo();
      if (message == "success") {
        debugPrint("🟡 Token: $token");
        isLoggedIn.value = true;
        return true;
      }
    }
    debugPrint("🟡 Token: $token");
    isLoggedIn.value = false;
    return false;
  }

  Future<void> logout() async {
    await SharedPrefsService.clear();
    Get.offAll(() => Login());
    customSnackBar("Successfully", "You have been logged out");
    isLoggedIn.value = false;
  }

  Future<void> setToken(String value) async {
    await SharedPrefsService.set('token', value);
    debugPrint('💾 Token Saved: $value');
  }

  /// Call this function to login with Google and post to your API
  Future<String> googleLogin() async {
    isLoading(true);
    try {
      var signIn = GoogleSignIn();
      var signInAccount = await signIn.signIn();
      if (signInAccount != null) {
        final response = await api.post("/api/v1/accounts/googleLogin/", {
          "email": signInAccount.email,
          "picture": signInAccount.photoUrl,
          "full_name": signInAccount.displayName,
          "google_id": signInAccount.id,
        });
        var body = jsonDecode(response.body);

        if (response.statusCode == 200) {
          Get.find<UserController>().setInfo(body['user']);
          setToken(body['access']);

          return "success";
        } else {
          return body['message'] ?? "Connection Error";
        }
      } else {
        return "Google Sign in failed.";
      }
    } catch (e) {
      return "Unexpected error: ${e.toString()}";
    } finally {
      isLoading(false);
    }
  }

  Future<String> facebookLogin() async {
    isLoading(true);
    try {
      // Trigger Facebook login
      final result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );

      if (result.status == LoginStatus.success) {
        final accessToken = result.accessToken!.tokenString;

        // // Optional: Get user info from Facebook
        // final userData = await FacebookAuth.instance.getUserData(
        //   fields: "email,name,picture.width(200)",
        // );

        // Post to backend
        final response = await api.post("api/v1/accounts/facebookLogin/", {
          // "email": userData['email'],
          // "picture": userData['picture']['data']['url'],
          // "full_name": userData['name'],
          // "facebook_id": userData['id'],
          "access_token": accessToken,
        });

        final body = jsonDecode(response.body);

        if (response.statusCode == 200) {
          Get.find<UserController>().setInfo(body['user']);
          setToken(body['access']);
          return "success";
        } else {
          return body['message'] ?? "Connection Error";
        }
      } else if (result.status == LoginStatus.cancelled) {
        return "Facebook login cancelled by user.";
      } else {
        return "Facebook login failed: ${result.message}";
      }
    } catch (e) {
      return "Unexpected error: ${e.toString()}";
    } finally {
      isLoading(false);
    }
  }

  Future<String> appleLogin() async {
    isLoading(true);
    try {
      // Trigger Apple Sign-In
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      // Post to backend
      final response = await api.post("/api/v1/accounts/appleLogin/", {
        "email": credential.email ?? "", // Apple may not provide email if previously used
        "full_name": credential.givenName != null
            ? "${credential.givenName} ${credential.familyName}"
            : "",
        "apple_id": credential.userIdentifier,
        "identity_token": credential.identityToken,
      });

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        Get.find<UserController>().setInfo(body['user']);
        setToken(body['access']);
        return "success";
      } else {
        return body['message'] ?? "Connection Error";
      }
    } catch (e) {
      return "Unexpected error: ${e.toString()}";
    } finally {
      isLoading(false);
    }
  }


}
