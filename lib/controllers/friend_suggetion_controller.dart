import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:wanderlink/models/match_user_model.dart';
import 'package:wanderlink/services/api_service.dart';

class FriendSuggetionController extends GetxController {
  final apiService = ApiService();
  var isLoading = false.obs;
  RxList<MatchedUser> matchedUsers = <MatchedUser>[].obs;  // Reactive list for matched users

  @override
  void onInit() {
    super.onInit();
    _sendContactsToAPI();
  }

  Future<void> _sendContactsToAPI() async {
    try {
      isLoading(true);
      final contacts = await _getContactsFromPhone();
      await _postContactsToAPI(contacts);
    } catch (e) {
      debugPrint('Error fetching and posting contacts: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<List<String>> _getContactsFromPhone() async {
    final contacts = await FlutterContacts.getContacts(withProperties: true);

    List<String> phoneNumbers = [];

    for (var c in contacts) {
      if (c.phones.isNotEmpty) {
        for (var phone in c.phones) {
          final normalizedNumber = _normalizePhoneNumber(phone.number);
          phoneNumbers.add(normalizedNumber);
        }
      }
    }

    debugPrint("✅ Fetched contacts: ${phoneNumbers.length}");
    return phoneNumbers;
  }

  String _normalizePhoneNumber(String number) {
    String cleaned = number.replaceAll(RegExp(r'[^\d+]'), '');
    return cleaned;
  }

  Future<void> _postContactsToAPI(List<String> contacts) async {
    final data = {
      'contacts': contacts,
    };

    try {
      final response = await apiService.post('api/v1/accounts/match-contacts/', data,authReq: true);
      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✅ Successfully posted contacts');
        final responseData = jsonDecode(response.body);
        _handleMatchedUsers(responseData);
      } else {
        debugPrint('Failed to post contacts: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error posting contacts: $e');
      throw Exception('Failed to post contacts. Please try again.');
    }
  }

  // Convert the raw JSON response into a list of MatchedUser objects
  void _handleMatchedUsers(Map<String, dynamic> responseData) {
    List<dynamic> usersJson = responseData['matched_users'] ?? [];
    matchedUsers.assignAll(
      usersJson.map((userJson) => MatchedUser.fromJson(userJson)).toList(),
    );
    debugPrint('Matched Users: ${matchedUsers.length}');
  }
}
