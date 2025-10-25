import 'dart:io';
import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
// import 'package:wanderlink/controllers/auth_controller.dart';
import 'package:wanderlink/services/shared_prefs_service.dart';

import '../controllers/auth_controller.dart';

class ApiService {
  final String devUrl = "http://10.10.12.111:8000/";
  final String prodUrl = "http://72.60.181.145:8000/";
  static final String imgUrl = "http://72.60.181.145:8000/";
  final bool inDevelopment = false;
  final bool showAPICalls = true;

  late final String baseUrl;
  int callCount = 0;

  ApiService() {
    baseUrl = inDevelopment ? devUrl : prodUrl;
  }

  void _logResponse(http.Response response, String method, Uri uri) {
    callCount++;
    debugPrint('🆔 $callCount');
    debugPrint('📥 [$method] Response from ${uri.toString()}');
    debugPrint('✅ Status Code: ${response.statusCode}');
    debugPrint('📦 Body: ${response.body}');
  }

  Future<Map<String, String>> _getHeaders(bool authReq) async {
    Map<String, String> headers = {'Content-Type': 'application/json'};
    if (authReq) {
      final token = await SharedPrefsService.get('token');
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // Create
  Future<http.Response> post(
    String endpoint,
    Map<String, dynamic> data, {
    bool isMultiPart = false,
    bool authReq = false,
  }) async {
    try {
      final headers = await _getHeaders(authReq);
      final uri = Uri.parse('$baseUrl$endpoint');

      http.Response response;

      if (isMultiPart) {
        var request = http.MultipartRequest('POST', uri);
        request.headers.addAll(headers);

        for (var entry in data.entries) {
          if (entry.value is File) {
            request.files.add(
              await http.MultipartFile.fromPath(
                entry.key,
                (entry.value as File).path,
              ),
            );
          } else {
            request.fields[entry.key] = jsonEncode(entry.value);
          }
        }

        var streamedResponse = await request.send();
        response = await http.Response.fromStream(streamedResponse);
      } else {
        response = await http.post(
          uri,
          headers: headers,
          body: jsonEncode(data),
        );
      }

      if (showAPICalls) _logResponse(response, 'POST', uri);
      _checkTokenExpiry(authReq, response);

      return response;
    } catch (e) {
      debugPrint('❗ POST Error: $e');
      throw Exception('Something went wrong. Please try again.');
    }
  }

  Future<http.Response> customPost(
      String endpoint,
      Map<String, dynamic> data, {
        bool isMultiPart = false,
        bool authReq = false,
      }) async {
    try {
      final headers = await _getHeaders(authReq);
      final uri = Uri.parse('$baseUrl$endpoint');

      http.Response response;

      if (isMultiPart) {
        final mpHeaders = Map<String, String>.from(headers);
        // Let MultipartRequest set Content-Type with correct boundary
        mpHeaders.remove('Content-Type');

        final request = http.MultipartRequest('POST', uri)..headers.addAll(mpHeaders);

        for (final entry in data.entries) {
          final key = entry.key;
          final value = entry.value;

          if (value == null) continue;

          if (value is File) {
            request.files.add(await http.MultipartFile.fromPath(key, value.path));
          } else if (value is bool || value is num) {
            request.fields[key] = value.toString();
          } else {
            // Strings like "2024-06", "bd", caption …
            request.fields[key] = value.toString();
          }
        }

        final streamed = await request.send();
        response = await http.Response.fromStream(streamed);
      } else {
        final jsonHeaders = Map<String, String>.from(headers)
          ..putIfAbsent('Content-Type', () => 'application/json');
        response = await http.post(uri, headers: jsonHeaders, body: jsonEncode(data));
      }

      if (showAPICalls) _logResponse(response, 'POST', uri);
      _checkTokenExpiry(authReq, response);

      return response;
    } catch (e) {
      debugPrint('❗ POST Error: $e');
      throw Exception('Something went wrong. Please try again.');
    }
  }



  // Read
  Future<http.Response> get(
    String endpoint, {
    Map<String, dynamic>? queryParams,
    bool authReq = false,
  }) async {
    try {
      final headers = await _getHeaders(authReq);
      final uri = Uri.parse(
        '$baseUrl$endpoint',
      ).replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: headers);

      if (showAPICalls) _logResponse(response, 'GET', uri);
      _checkTokenExpiry(authReq, response);

      return response;
    } catch (e) {
      debugPrint('❗ GET Error: $e');
      throw Exception('Something went wrong. Please try again.');
    }
  }

  // Put (Update)
  Future<http.Response> put(
      String endpoint,
      Map<String, dynamic> data, {
        bool authReq = false,
      }) async {
    try {
      final headers = await _getHeaders(authReq);
      final uri = Uri.parse('$baseUrl$endpoint');

      http.Response response;

      bool hasFile = data.values.any((value) => value is File);

      if (hasFile) {
        var request = http.MultipartRequest('PUT', uri);
        request.headers.addAll(headers);

        for (final entry in data.entries) {
          final key = entry.key;
          final value = entry.value;
          if (value is File) {
            request.files.add(
              await http.MultipartFile.fromPath(key, value.path),
            );
          } else {
            request.fields[key] = value.toString();
          }
        }

        var streamedResponse = await request.send();
        response = await http.Response.fromStream(streamedResponse);
      } else {
        response = await http.put(
          uri,
          headers: headers,
          body: jsonEncode(data),
        );
      }

      if (showAPICalls) _logResponse(response, 'PUT', uri);
      _checkTokenExpiry(authReq, response);

      return response;
    } catch (e) {
      debugPrint('❗ PUT Error: $e');
      throw Exception('Something went wrong. Please try again.');
    }
  }

  // Patch (Update)
  Future<http.Response> patch(
    String endpoint,
    Map<String, dynamic> data, {
    bool authReq = false,
  }) async {
    try {
      final headers = await _getHeaders(authReq);
      final uri = Uri.parse('$baseUrl$endpoint');

      http.Response response;

      bool hasFile = data.values.any((value) => value is File);

      if (hasFile) {
        var request = http.MultipartRequest('PATCH', uri);
        request.headers.addAll(headers);

        for (final entry in data.entries) {
          final key = entry.key;
          final value = entry.value;
          if (value is File) {
            request.files.add(
              await http.MultipartFile.fromPath(key, value.path),
            );
          } else {
            request.fields[key] = value.toString();
          }
        }

        var streamedResponse = await request.send();
        response = await http.Response.fromStream(streamedResponse);
      } else {
        response = await http.patch(
          uri,
          headers: headers,
          body: jsonEncode(data),
        );
      }

      if (showAPICalls) _logResponse(response, 'PATCH', uri);
      _checkTokenExpiry(authReq, response);

      return response;
    } catch (e) {
      debugPrint('❗ PATCH Error: $e');
      throw Exception('Something went wrong. Please try again.');
    }
  }

  // Delete
  Future<http.Response> delete(String endpoint, {bool authReq = false}) async {
    try {
      final headers = await _getHeaders(authReq);
      final uri = Uri.parse('$baseUrl$endpoint');
      final response = await http.delete(uri, headers: headers);

      if (showAPICalls) _logResponse(response, 'DELETE', uri);
      _checkTokenExpiry(authReq, response);

      return response;
    } catch (e) {
      debugPrint('❗ DELETE Error: $e');
      throw Exception('Something went wrong. Please try again.');
    }
  }

  Future<http.Response> customDelete(
      String endpoint,
      Map<String, dynamic> data, {
        bool isMultiPart = false,
        bool authReq = false,
      }) async {
    try {
      final headers = await _getHeaders(authReq);
      final uri = Uri.parse('$baseUrl$endpoint');

      http.Response response;

      if (isMultiPart) {
        var request = http.MultipartRequest('POST', uri);
        request.headers.addAll(headers);

        for (var entry in data.entries) {
          if (entry.value is File) {
            request.files.add(
              await http.MultipartFile.fromPath(
                entry.key,
                (entry.value as File).path,
              ),
            );
          } else {
            request.fields[entry.key] = jsonEncode(entry.value);
          }
        }

        var streamedResponse = await request.send();
        response = await http.Response.fromStream(streamedResponse);
      } else {
        // Set content type for JSON body
        headers['Content-Type'] = 'application/json';
        response = await http.delete(
          uri,
          headers: headers,
          body: jsonEncode(data),
        );
      }

      if (showAPICalls) _logResponse(response, 'DELETE', uri);
      _checkTokenExpiry(authReq, response);

      return response;
    } catch (e) {
      debugPrint('❗ DELETE Error: $e');
      throw Exception('Something went wrong. Please try again.');
    }
  }


  static String? getImgUrl(String? img) {
    if (img == "" || img == null) {
      return null;
    } else {
      return imgUrl + img;
    }
  }

  Future<void> setToken(String token) async {
    await SharedPrefsService.set('token', token);
    debugPrint('💾 Token Saved: $token');
  }

  void _checkTokenExpiry(bool authReq, http.Response response) {
    if (response.statusCode == 401 && authReq) {
      Get.find<AuthController>().logout();
    }
  }

  /// POST multipart helper
  Future<http.StreamedResponse> postMultipart(
      String endpoint, {
        required Map<String, String> fields,
        required List<http.MultipartFile> files,
        bool authReq = false,
      }) async {
    try {
      // Build URL
      final uri = Uri.parse('$baseUrl$endpoint');

      // Headers (remove Content-Type to let MultipartRequest set the boundary)
      final headers = await _getHeaders(authReq);
      final mpHeaders = Map<String, String>.from(headers)..remove('Content-Type');

      // Build request
      final req = http.MultipartRequest('POST', uri)..headers.addAll(mpHeaders);
      if (fields.isNotEmpty) req.fields.addAll(fields);
      if (files.isNotEmpty) req.files.addAll(files);

      // Send
      final streamed = await req.send();

      // Optional logging like the other methods
      if (showAPICalls) {
        // We don't have a full http.Response yet; create a lightweight one for logging
        final cloneResp = http.Response('', streamed.statusCode,
            request: streamed.request, headers: streamed.headers);
        _logResponse(cloneResp, 'POST (multipart)', uri);
      }

      // Token expiry check (we only have status code here)
      if (streamed.statusCode == 401 && authReq) {
        Get.find<AuthController>().logout();
      }

      return streamed;
    } catch (e) {
      debugPrint('❗ POST Multipart Error: $e');
      rethrow;
    }
  }

}
