import 'dart:io';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import 'package:wanderlink/views/base/custom_button.dart';
import 'package:wanderlink/views/base/custom_text_field.dart';
import '../onboarding/onboarding1.dart';

class CreateUsername extends StatefulWidget {
  final void Function(String?) onSubmit;
  final String email;
  final String name;
  final File image;
  final String phone;
  final String livesIn;
  final DateTime? birthDate;
  final String countryFrom;
  final bool publicProfile;
  final bool connectContacts;

  const CreateUsername({super.key, required this.onSubmit, required this.email, required this.name, required this.image, required this.phone, required this.livesIn, required this.birthDate, required this.countryFrom, required this.publicProfile, required this.connectContacts});

  @override
  State<CreateUsername> createState() => _CreateUsernameState();
}

class _CreateUsernameState extends State<CreateUsername> {
  final TextEditingController userNameController = TextEditingController();
  late final formattedDob = DateFormat('yyyy-MM-dd').format(widget.birthDate!);
  String? errorText = "This username already exists";

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 38),
        Text(
          "Country From",
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 26),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48),
          child: CustomTextField(
              controller: userNameController,
              errorText: errorText, darkerShadow: false),
        ),
        const SizedBox(height: 245),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48),
          child: CustomButton(
            text: "Save",
            onTap: () async {
              // widget.onSubmit(errorText);
              final message = await Get.find<UserController>().updateInfo(
                {
                  "email": widget.email,
                  "full_name": widget.name,
                  "username": userNameController.text,
                  "profile_pic": widget.image,
                  "phone": widget.phone,
                  "dob": formattedDob,
                  "country": widget.countryFrom,
                  "lives_in": widget.livesIn,
                  "public_profile": widget.publicProfile,
                  "connect_contacts": widget.connectContacts,

                },
              );
              if (message == "success") {
                Get.to(() => Onboarding1());
              }
            },
          ),
        ),
      ],
    );
  }

}
