import 'package:anywork_frontend/core/network/api_client.dart';
import 'package:anywork_frontend/core/network/api_endpoints.dart';
import 'package:flutter/material.dart';

class TaskService {
  final ApiClient _client = ApiClient();

  /// 🔹 Get all tasks
  Future<Map<String, dynamic>> getAllTasks() async {
    return await _client.get(ApiEndpoints.tasks, requiresAuth: true);
  }

  /// 🔹 Get categories
  Future<Map<String, dynamic>> getCategories() async {
    return await _client.get(ApiEndpoints.categories);
  }

  /// 🔹 Post task
  Future<Map<String, dynamic>> postTask({
    required String category,
    required String description,
    required double amount,
    required String type,
    required String location,
    String? deadline,
  }) async {
    final body = {
      "category": category,
      "description": description,
      "budget": {"amount": amount, "type": type},
      "location": location,
      "deadline": deadline,
    };

    debugPrint("postTask body: $body");

    final res = await _client.post(
      ApiEndpoints.tasks,
      requiresAuth: true,
      body: body,
    );

    debugPrint("postTask response: $res");
    return res;
  }

  /// 🔹 My posted tasks
  Future<Map<String, dynamic>> getMyPostedTasks() async {
    return await _client.get(ApiEndpoints.myPosted, requiresAuth: true);
  }

  /// 🔹 My tasks (ongoing/accepted)
  Future<Map<String, dynamic>> getMyTasks() async {
    return await _client.get(ApiEndpoints.myTasks, requiresAuth: true);
  }

  /// 🔹 Accept task
  Future<Map<String, dynamic>> acceptTask({required String taskId}) async {
    return await _client.put(
      "${ApiEndpoints.tasks}/$taskId/accept",
      requiresAuth: true,
    );
  }

  /// 🔹 Complete task
  Future<Map<String, dynamic>> completeTask({required String taskId}) async {
    return await _client.put(
      "${ApiEndpoints.tasks}/$taskId/complete",
      requiresAuth: true,
    );
  }

  /// 🔹 Rate worker
  Future<Map<String, dynamic>> rateWorker({
    required String taskId,
    required int score,
    String? review,
  }) async {
    return await _client.post(
      "${ApiEndpoints.tasks}/$taskId/rate",
      requiresAuth: true,
      body: {"score": score, "review": review},
    );
  }

  /// Apply for task (applicant)
  Future<Map<String, dynamic>> applyForTask({required String taskId}) async {
    debugPrint(">>> API CALL: APPLY TASK ID = $taskId");

    final res = await _client.put(
      ApiEndpoints.applyForTask(taskId),
      requiresAuth: true,
    );

    debugPrint(">>> API RESPONSE: $res");

    return res;
  }

  /// Assign task to applicant (poster)
  Future<Map<String, dynamic>> assignTask({
    required String taskId,
    required String applicantId,
  }) async {
    return await _client.put(
      "${ApiEndpoints.tasks}/$taskId/assign",
      requiresAuth: true,
      body: {"applicantId": applicantId},
    );
  }

  /// Get single task by ID
  Future<Map<String, dynamic>> getTaskById(String taskId) async {
    return await _client.get(
      "${ApiEndpoints.tasks}/$taskId",
      requiresAuth: true,
    );
  }

  /// Get applicants for a task
  Future<Map<String, dynamic>> getTaskApplicants(String taskId) async {
    return await _client.get(
      "${ApiEndpoints.tasks}/$taskId/applicants",
      requiresAuth: true,
    );
  }
}

/// task service class
