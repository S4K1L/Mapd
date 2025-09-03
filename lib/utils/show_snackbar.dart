import 'package:flutter/material.dart';
import 'package:get/get.dart';

void customSnackBar(String title, String message) {
  Get.snackbar(
    title,
    message,
    colorText: Colors.blue.shade500,
    backgroundColor: Colors.white,
  );
}