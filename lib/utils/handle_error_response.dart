import 'dart:convert';
import 'package:wanderlink/utils/show_snackbar.dart';

void handleErrorResponse(String responseBody) {
  final data = jsonDecode(responseBody);

  if (data["errors"] != null) {
    final errors = data["errors"] as Map<String, dynamic>;

    final firstKey = errors.keys.first;
    final firstMessage = errors[firstKey][0];

    customSnackBar("Error", firstMessage);
  } else if (data["message"] != null) {
    customSnackBar("Error", data["message"]);
  }
}
