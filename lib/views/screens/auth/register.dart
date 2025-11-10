import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/auth_controller.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/utils/show_snackbar.dart';
import 'package:wanderlink/views/base/custom_button.dart';
import 'package:wanderlink/views/base/custom_text_field.dart';
import 'package:wanderlink/views/screens/auth/create_profile.dart';
import 'package:wanderlink/views/screens/auth/login.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final AuthController controller = Get.put(AuthController());
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final conPassCtrl = TextEditingController();

  void onClick() async {
    String email = emailCtrl.text.trim();
    String password = passCtrl.text.trim();
    String confirmPassword = conPassCtrl.text.trim();
    if (email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      customSnackBar("Validation failed.", "Field cannot be empty.");
    }
    if (passCtrl.text == conPassCtrl.text) {
      final message = await controller.signup(email, password, confirmPassword);
      if (message == "success") {
        Get.to(() => CreateProfile(email: email));
      } else {
        customSnackBar("Validation failed.", message);
      }
    } else {
      customSnackBar(
        "Validation failed.",
        "Password and confirm password do not match.",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // keep default true so content shifts for keyboard
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Background covers the whole screen reliably
          Positioned.fill(
            child: Image.asset(
              "assets/images/bg2.png",
              fit: BoxFit.cover,
            ),
          ),

          // Foreground content
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bottomInset = MediaQuery.of(context).viewInsets.bottom;
                return SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: bottomInset),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 20),
                        Center(
                          child: Hero(
                            tag: "logo",
                            child: CustomSvg(asset: "assets/icons/logo.svg"),
                          ),
                        ),
                        SizedBox(height: MediaQuery.of(context).size.height/8),

                        // White rounded container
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
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: 36),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  "Glad to have you join us!",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 25,
                                    color: Color(0xff0F9BE9),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 26),
                              const Text(
                                "Let‘s get started",
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 17, color: Colors.black),
                              ),
                              const SizedBox(height: 56),

                              CustomTextField(
                                leading: "assets/icons/email.svg",
                                hintText: "Email...",
                                controller: emailCtrl,
                                darkerShadow: false,
                              ),
                              const SizedBox(height: 18),
                              CustomTextField(
                                leading: "assets/icons/password.svg",
                                hintText: "Password...",
                                controller: passCtrl,
                                isPassword: true,
                                darkerShadow: false,
                              ),
                              const SizedBox(height: 18),
                              CustomTextField(
                                leading: "assets/icons/password.svg",
                                hintText: "Retype Password . . .",
                                controller: conPassCtrl,
                                isPassword: true,
                                darkerShadow: false,
                              ),
                              const SizedBox(height: 32),

                              Obx(() => CustomButton(
                                isLoading: controller.isLoading.value,
                                text: "Continue",
                                trailing: "assets/icons/arrow_right.svg",
                                onTap: onClick,
                              )),

                              const SizedBox(height: 24),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    "Already Have An Account?",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xff20222C),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => Get.off(() => const Login()),
                                    child: const Text(
                                      " Sign In ",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xffFC5C00),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              // Give some breathing space; scroll will handle overflow
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
