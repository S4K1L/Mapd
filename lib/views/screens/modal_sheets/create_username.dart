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

  const CreateUsername({
    super.key,
    required this.onSubmit,
    required this.email,
    required this.name,
    required this.image,
    required this.phone,
    required this.livesIn,
    required this.birthDate,
    required this.countryFrom,
    required this.publicProfile,
    required this.connectContacts,
  });

  @override
  State<CreateUsername> createState() => _CreateUsernameState();
}

class _CreateUsernameState extends State<CreateUsername> {
  final TextEditingController userNameController = TextEditingController();
  late final formattedDob = DateFormat('yyyy-MM-dd').format(widget.birthDate!);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 38),
        const Text(
          "Select Username",
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 26),
        UsernameForm(userNameController: userNameController),
        const SizedBox(height: 245),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48),
          child: CustomButton(
            text: "Save",
            onTap: () async {
              final text = userNameController.text.trim();
              if (text.isEmpty || text.length < 4) {
                Get.snackbar("Error", "Please enter a valid username");
                return;
              }

              debugPrint("=====>Profile Picture: ${widget.image}");

              final message = await Get.find<UserController>().updateInfo(
                {
                  "email": widget.email,
                  "full_name": widget.name,
                  "username": text,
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
              } else {
                Get.snackbar("Error", message);
              }
            },
          ),
        ),
      ],
    );
  }
}

class UsernameForm extends StatefulWidget {
  final TextEditingController userNameController;
  const UsernameForm({super.key, required this.userNameController});

  @override
  State<UsernameForm> createState() => _UsernameFormState();
}

class _UsernameFormState extends State<UsernameForm> {
  String? errorText;

  @override
  void initState() {
    super.initState();
    widget.userNameController.addListener(_validateUsername);
  }

  void _validateUsername() {
    final text = widget.userNameController.text.trim();
    setState(() {
      if (text.isEmpty) {
        errorText = "Username cannot be empty";
      } else if (text.length < 4) {
        errorText = "Username must be at least 4 characters";
      } else {
        errorText = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: CustomTextField(
        controller: widget.userNameController,
        errorText: errorText,
        darkerShadow: false,
      ),
    );
  }
}

