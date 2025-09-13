import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/shared_prefs_service.dart';
import '../utils/app_constants.dart';
import '../utils/handle_error_response.dart';
import '../utils/show_snackbar.dart';
import '../views/screens/auth/login.dart';
import 'dart:io' show Platform;
import 'package:crypto/crypto.dart';
import 'dart:convert';

class AuthController extends GetxController {
  RxBool isLoggedIn = RxBool(false);
  final api = ApiService();
  final user = Rxn<User>();

  final UserController controller = Get.put(UserController());
  String _sha256of(String input) => sha256.convert(utf8.encode(input)).toString();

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
        user.value = User.fromJson(body['data']['user']);
        controller.setInfo(body['data']['user']);
          setToken(body['access_token']);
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
    isLoggedIn.value = false;
  }

  Future<void> setToken(String value) async {
    await SharedPrefsService.set('token', value);
    debugPrint('💾 Token Saved: $value');
  }

  Future<String> googleLogin() async {
    isLoading(true);
    try {
      final googleSignIn = GoogleSignIn(
        scopes: const ['email', 'profile'],
      );

      final account = await googleSignIn.signIn();
      if (account == null) {
        debugPrint("ℹ️ Google sign-in cancelled by user.");
        return "Google sign-in cancelled.";
      }

      // NOTE: On Android, idToken is null unless you set serverClientId.
      final auth = await account.authentication;
      debugPrint("Google auth: idToken=${auth.idToken?.substring(0, 12)}..., accessToken=${auth.accessToken != null}");

      // Send ONLY what your backend asked for:
      final payload = {
        "email": account.email,
        "full_name": account.displayName ?? "",
        "google_id": account.id,
        "picture": account.photoUrl ?? "",
      };

      debugPrint("➡️ POST /api/v1/auth/google_login/ payload=$payload");

      final response = await api.post("api/v1/accounts/googleLogin/", payload);
      Map<String, dynamic> body;
      try {
        body = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (_) {
        debugPrint("❌ Invalid JSON from server: ${response.body}");
        return "Invalid server response.";
      }

      debugPrint("📩 status=${response.statusCode} success=${body['success']} msg=${body['message']}");

      if (response.statusCode == 200 && body['success'] == true) {
        final userProfile = body['data']?['user_profile'];
        final access = body['access'];
        if (userProfile == null || access == null) {
          return "Login failed: missing data.";
        }
        Get.find<UserController>().setInfo(userProfile);
        setToken(access);
        debugPrint("🎉 Login success for ${userProfile['email']}");
        return "success";
      } else {
        final msg = (body['message'] as String?)?.trim() ?? "Authentication failed.";
        debugPrint("❌ Backend refused login: $msg");
        return msg;
      }
    } catch (e) {
      debugPrint("⚠️ Unexpected error during googleLogin: $e");
      return "Unexpected error: ${e.toString()}";
    } finally {
      isLoading(false);
    }
  }



  Future<String> facebookLogin() async {
    isLoading(true);
    try {
      final result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );

      if (result.status == LoginStatus.success) {
        final accessToken = result.accessToken!.tokenString;

        // (optional) you can still get userData here, but don't send it to server
        // the server fetches it securely
        // final userData = await FacebookAuth.instance.getUserData(fields: "email,name,picture.width(200)");

        final response = await api.post("api/v1/accounts/facebookLogin/", {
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
      return "Unexpected error: $e";
    } finally {
      isLoading(false);
    }
  }


  Future<String> appleLogin() async {
    isLoading(true);
    try {
      // Required only on Android
      WebAuthenticationOptions? webOpts;
      if (Platform.isAndroid) {
        webOpts = WebAuthenticationOptions(
          clientId: 'com.yourapp.auth', // <-- your Apple Service ID
          redirectUri: Uri.parse('https://your-domain.com/callbacks/sign_in_with_apple'),
        );
      }

      // Random nonce/state per request
      final rawNonce = DateTime.now().millisecondsSinceEpoch.toString();
      final nonce = _sha256of(rawNonce);

      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        webAuthenticationOptions: webOpts, // <-- REQUIRED on Android
        nonce: nonce,                      // good practice for both platforms
        state: rawNonce,
      );

      // Send to backend for verification & JWT minting
      final res = await api.post("api/v1/accounts/appleLogin/", {
        "identity_token": credential.identityToken,  // JWT from Apple
        "authorization_code": credential.authorizationCode, // optional but useful
        "user_identifier": credential.userIdentifier,
        "full_name": credential.givenName != null
            ? "${credential.givenName} ${credential.familyName}"
            : "",
        "email": credential.email ?? "",
        "nonce": nonce,
      });

      final body = jsonDecode(res.body);
      if (res.statusCode == 200) {
        Get.find<UserController>().setInfo(body['user']);
        setToken(body['access']);
        return "success";
      } else {
        return body['message'] ?? "Connection Error";
      }
    } catch (e) {
      return "Unexpected error: $e";
    } finally {
      isLoading(false);
    }
  }


}
