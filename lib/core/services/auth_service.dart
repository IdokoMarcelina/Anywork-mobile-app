import 'dart:convert';

import 'package:anywork_frontend/core/network/api_client.dart';
import 'package:anywork_frontend/core/network/api_endpoints.dart';
import 'package:anywork_frontend/core/services/auth_storage.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart'; // XFile
import 'package:mime/mime.dart'; // lookupMimeType

class AuthService {
  final ApiClient _client = ApiClient();

  // SIGNUP
  Future<Map<String, dynamic>> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    return await _client.post(
      ApiEndpoints.signup,
      body: {"name": name, "email": email, "password": password},
    );
  }

  // LOGIN
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await _client.post(
      ApiEndpoints.login,
      body: {"email": email, "password": password},
    );

    await AuthStorage.saveSession(
      token: res['token'],
      userId: res['user']['id'],
    );

    return res;
  }

  // GET USER
  Future<Map<String, dynamic>> getMe() async {
    final res = await _client.get(ApiEndpoints.me, requiresAuth: true);
    return res;
  }

  // LOGOUT
  Future<void> logout() async {
    await AuthStorage.clearSession();
  }

  // VERIFY OTP
  Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    return await _client.post(
      ApiEndpoints.verify,
      body: {"email": email, "otp": otp},
    );
  }

  // HOME DATA (protected)
  Future<Map<String, dynamic>> getHome({required String token}) async {
    return await _client.get(ApiEndpoints.tasks, requiresAuth: true);
  }

  // UPDATE PROFILE
  // Uses XFile instead of dart:io File — works on web + mobile.
  // MultipartFile.fromBytes reads raw bytes via XFile.readAsBytes(),
  // which is supported on all platforms.
  Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? skill,
    XFile? imageFile, // ← changed from File to XFile
  }) async {
    final uri = Uri.parse("${ApiEndpoints.baseUrl}${ApiEndpoints.editProfile}");

    final request = http.MultipartRequest("PUT", uri);

    final token = await AuthStorage.getToken();
    request.headers['Authorization'] = 'Bearer $token';

    if (name != null) request.fields['name'] = name;
    if (skill != null) request.fields['skill'] = skill;

    if (imageFile != null) {
      final bytes = await imageFile.readAsBytes(); // works on web + mobile
      final mimeType = lookupMimeType(imageFile.name) ?? 'image/jpeg';

      request.files.add(
        http.MultipartFile.fromBytes(
          "avatar",
          bytes,
          filename: imageFile.name,
          contentType: http.MediaType.parse(mimeType),
        ),
      );
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    return jsonDecode(response.body);
  }

  // CHANGE PASSWORD
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final uri = Uri.parse(
      "${ApiEndpoints.baseUrl}${ApiEndpoints.changePassword}",
    );

    final token = await AuthStorage.getToken();

    debugPrint("changePassword URL: $uri");
    debugPrint("changePassword token: $token");

    final response = await http.put(
      uri,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "currentPassword": currentPassword,
        "newPassword": newPassword,
      }),
    );

    debugPrint("changePassword status: ${response.statusCode}");
    debugPrint("changePassword body: ${response.body}");

    final data = jsonDecode(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(data['message'] ?? "Password change failed");
    }

    return data;
  }
}
