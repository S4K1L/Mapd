import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/views/base/custom_button.dart';
import 'package:wanderlink/views/base/custom_text_field.dart';
import 'package:wanderlink/views/screens/auth/create_profile.dart';
import 'package:wanderlink/views/screens/auth/forgot_password.dart';
import 'package:wanderlink/views/screens/auth/register.dart';
import 'package:wanderlink/views/screens/home/home.dart';

import '../../../controllers/auth_controller.dart';
import '../../../utils/show_snackbar.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final AuthController authController = Get.find<AuthController>();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  void onClick() async {
    String email = emailCtrl.text.trim();
    String password = passCtrl.text.trim();
    if (email.isEmpty || password.isEmpty) {
      customSnackBar("Validation failed.", "Field cannot be empty.");
      return;
    }
    final message = await Get.find<AuthController>().login(email, password);
    if (message == "success") {
      Get.offAll(() => const Home());
    } else {
      customSnackBar("Validation failed.", message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          Image.asset(
            "assets/images/bg2.png",
            height: size.height,
            width: size.width,
            fit: BoxFit.cover,
          ),
          SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: size.height),
              child: IntrinsicHeight(
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      const SizedBox(height: 20),
                      Hero(
                        tag: "logo",
                        child: CustomSvg(asset: "assets/icons/logo.svg"),
                      ),
                      SizedBox(height: MediaQuery.of(context).size.height / 16),
                      Container(
                        height: MediaQuery.of(context).size.height,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha((70 * 2.55).toInt()),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(30),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(height: 36),
                            const Text(
                              "WELCOME!",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 25,
                                color: Color(0xff0F9BE9),
                              ),
                            ),
                            const SizedBox(height: 26),
                            const Text(
                              "Sign in to continue",
                              style: TextStyle(
                                fontSize: 17,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 38),
                            CustomTextField(
                              leading: "assets/icons/email.svg",
                              hintText: "Email...",
                              controller: emailCtrl,
                              darkerShadow: false,
                            ),
                            const SizedBox(height: 21),
                            CustomTextField(
                              leading: "assets/icons/password.svg",
                              hintText: "Password...",
                              controller: passCtrl,
                              isPassword: true,
                              darkerShadow: false,
                            ),
                            const SizedBox(height: 24),
                            Align(
                              alignment: Alignment.centerRight,
                              child: InkWell(
                                onTap: () {
                                  Get.to(() => const ForgotPassword());
                                },
                                child: const Text(
                                  "Forgot Password?",
                                  style: TextStyle(color: Color(0xff0F9BE9)),
                                ),
                              ),
                            ),
                            const SizedBox(height: 43),
                            Obx(
                              () => CustomButton(
                                isLoading: authController.isLoading.value,
                                text: "Login",
                                trailing: "assets/icons/arrow_right.svg",
                                onTap: onClick,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: const [
                                Expanded(child: Divider()),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 12),
                                  child: Text(
                                    "or continue with",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xff20222C),
                                    ),
                                  ),
                                ),
                                Expanded(child: Divider()),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                OtherLoginButton(
                                  onPress: () => authController
                                      .facebookLogin()
                                      .then((message) {
                                        if (message == "success") {
                                          Get.offAll(() => const Home());
                                        } else {
                                          customSnackBar("Error", message);
                                        }
                                      }),
                                  image: "facebook",
                                ),
                                const SizedBox(width: 12),
                                OtherLoginButton(
                                  onPress: () => authController
                                      .googleLogin()
                                      .then((message) {
                                        if (message == "success") {
                                          Get.offAll(() => Home());
                                        } else if (message.contains(
                                          "create_profile",
                                        )) {
                                          Get.to(
                                            () => CreateProfile(
                                              siginMethod: message.split(
                                                " ",
                                              )[1],
                                              email: message.split(" ").last,
                                            ),
                                          );
                                        } else {
                                          customSnackBar("ERROR", message);
                                        }
                                      }),
                                  image: "google",
                                ),
                                const SizedBox(width: 12),
                                OtherLoginButton(
                                  onPress: () => authController
                                      .appleLogin()
                                      .then((message) {
                                        if (message == "success") {
                                          Get.offAll(() => Home());
                                        } else if (message.contains(
                                          "create_profile",
                                        )) {
                                          Get.to(
                                            () => CreateProfile(
                                              siginMethod: message.split(
                                                " ",
                                              )[1],
                                              email: message.split(" ").last,
                                            ),
                                          );
                                        } else {
                                          customSnackBar("ERROR", message);
                                        }
                                      }),
                                  image: "apple",
                                ),
                              ],
                            ),
                            const SizedBox(height: 26),
                            SafeArea(
                              top: false,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    "Don’t Have An Account?",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xff20222C),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      Get.to(() => const Register());
                                    },
                                    child: const Text(
                                      " Register Now ",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xffFC5C00),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OtherLoginButton extends StatelessWidget {
  final VoidCallback onPress;
  final String image;

  const OtherLoginButton({
    super.key,
    required this.onPress,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPress,
      child: Container(
        height: 45,
        width: 45,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Center(child: CustomSvg(asset: "assets/icons/$image.svg")),
      ),
    );
  }
}
