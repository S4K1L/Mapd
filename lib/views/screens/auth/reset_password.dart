import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/auth_controller.dart';
import 'package:wanderlink/views/base/custom_button.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:wanderlink/views/base/custom_text_field.dart';
import 'package:wanderlink/views/screens/auth/login.dart';

import '../../../utils/show_snackbar.dart';

class ResetPassword extends StatefulWidget {
  const ResetPassword({super.key});

  @override
  State<ResetPassword> createState() => _ResetPasswordState();
}

class _ResetPasswordState extends State<ResetPassword> {
  final AuthController controller = Get.find<AuthController>();
  final passCtrl = TextEditingController();
  final conPassCtrl = TextEditingController();

  void onClick() async {}

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      hasNavbar: false,
      appbarPadding: false,
      children: [
        Text(
          "Reset Your Password",
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 22),
        ),
        const SizedBox(height: 47),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: CustomTextField(
            hintText: "New Password...",
            controller: passCtrl,
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: CustomTextField(
            hintText: "Retype your new Password...",
            controller: conPassCtrl,
          ),
        ),
        const SizedBox(height: 96),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Obx(()=>CustomButton(
            isLoading: controller.isLoading.value,
            text: "Save",
            onTap: () async {
              if(passCtrl.text.isEmpty || conPassCtrl.text.isEmpty){
                customSnackBar("Error", "Passwords cannot be empty");
                return;
              }
              if (passCtrl.text != conPassCtrl.text) {
                customSnackBar("Error", "Passwords do not match");
                return;
              }
              final message = await controller.resetPassword(
                passCtrl.text,
                conPassCtrl.text,
              );
              if (message == "success") {
                customSnackBar("Success", "Password changed successfully");
                Get.offAll(() => Login());
              }
            },
          ),),
        ),
      ],
    );
  }
}
