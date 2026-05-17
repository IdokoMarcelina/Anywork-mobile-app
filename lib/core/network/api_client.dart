import 'dart:convert';
import 'dart:io';
import 'package:anywork_frontend/core/network/api_exception.dart';
import 'package:anywork_frontend/core/services/auth_storage.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'api_endpoints.dart';

class ApiClient {
  final http.Client _client = http.Client();

  Future<Map<String, String>> _headers({bool requiresAuth = false, bool hasBody = true}) async {
    final headers = <String, String>{};
    if (hasBody) {
      headers['Content-Type'] = 'application/json';
    }

    if (requiresAuth) {
      final token = await AuthStorage.getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  // =========================
  // POST
  // =========================
  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = false,
  }) async {
    try {
      final uri = Uri.parse("${ApiEndpoints.baseUrl}$endpoint");

      final hasBody = body != null;
      final response = await _client.post(
        uri,
        headers: await _headers(requiresAuth: requiresAuth, hasBody: hasBody),
        body: hasBody ? jsonEncode(body) : null,
      );

      return _handleResponse(response);
    } on SocketException {
      throw NetworkException();
    }
  }

  // =========================
  // GET
  // =========================
  Future<Map<String, dynamic>> get(
    String endpoint, {
    bool requiresAuth = false,
  }) async {
    try {
      final uri = Uri.parse("${ApiEndpoints.baseUrl}$endpoint");

      final response = await _client.get(
        uri,
        headers: await _headers(requiresAuth: requiresAuth),
      );

      return _handleResponse(response);
    } on SocketException {
      throw NetworkException();
    }
  }

  // =========================
  // PUT
  // =========================
  Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = false,
  }) async {
    try {
      final uri = Uri.parse("${ApiEndpoints.baseUrl}$endpoint");

      debugPrint("🌍 FULL URL: $uri");

      final hasBody = body != null;
      final response = await _client.put(
        uri,
        headers: await _headers(requiresAuth: requiresAuth, hasBody: hasBody),
        body: hasBody ? jsonEncode(body) : null,
      );

      debugPrint("📦 RAW RESPONSE: ${response.body}");

      return _handleResponse(response);
    } on SocketException {
      throw NetworkException();
    }
  }

  // =========================
  // RESPONSE HANDLER (FIXED)
  // =========================
  Map<String, dynamic> _handleResponse(http.Response response) {
    // Only parse JSON here — do NOT wrap the switch in try/catch,
    // otherwise thrown ApiExceptions get swallowed and re-thrown
    // as "Server returned invalid response".
    late final dynamic data;
    try {
      data = jsonDecode(response.body);
    } catch (_) {
      debugPrint("❌ NON-JSON RESPONSE:\n${response.body}");
      throw ApiException(
        message: "Server returned invalid response",
        statusCode: response.statusCode,
      );
    }

    switch (response.statusCode) {
      case 200:
      case 201:
        return data;

      case 400:
        throw ApiException(
          message: data["message"] ?? "Bad request",
          statusCode: 400,
        );

      case 401:
        throw UnauthorizedException();

      case 500:
        throw ServerException();

      default:
        throw ApiException(
          message: data["message"] ?? "Unexpected error",
          statusCode: response.statusCode,
        );
    }
  }
}
