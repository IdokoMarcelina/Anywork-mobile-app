import 'package:anywork_frontend/core/network/api_exception.dart';
import 'package:anywork_frontend/core/services/task_service.dart';
import 'package:flutter/material.dart';

class TaskProvider extends ChangeNotifier {
  final TaskService _taskService = TaskService();

  /// =========================
  /// HOME TASKS (GLOBAL FEED)
  /// =========================
  List<Map<String, dynamic>> _tasks = [];
  bool _isLoading = false;

  List<Map<String, dynamic>> get tasks => _tasks;
  bool get isLoading => _isLoading;

  /// =========================
  /// MY TASKS (USER SPECIFIC)
  /// =========================
  List<Map<String, dynamic>> _postedTasks = [];
  List<Map<String, dynamic>> _ongoingTasks = [];
  List<Map<String, dynamic>> _completedTasks = [];

  bool _isMyTasksLoading = false;

  List<Map<String, dynamic>> get postedTasks => _postedTasks;
  List<Map<String, dynamic>> get ongoingTasks => _ongoingTasks;
  List<Map<String, dynamic>> get completedTasks => _completedTasks;
  bool get isMyTasksLoading => _isMyTasksLoading;

  /// =========================
  /// HOME FEED
  /// =========================
  Future<void> fetchTasks() async {
    _isLoading = true;
    notifyListeners();

    try {
      final res = await _taskService.getAllTasks();
      final rawTasks = res['tasks'] as List<dynamic>? ?? [];
      _tasks = rawTasks
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (e) {
      debugPrint("fetchTasks error: $e");
      _tasks = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// =========================
  /// POST TASK
  /// =========================
  Future<bool> postTask({
    required String category,
    required String description,
    required double amount,
    required String type,
    required String location,
    String? deadline,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _taskService.postTask(
        category: category,
        description: description,
        amount: amount,
        type: type,
        location: location,
        deadline: deadline,
      );

      await fetchTasks(); // refresh feed after posting
      return true;
    } catch (e) {
      debugPrint("postTask error: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// =========================
  /// MY TASKS
  /// =========================
  Future<void> fetchMyTasks() async {
    _isMyTasksLoading = true;
    notifyListeners();

    try {
      // Call both endpoints in parallel
      final results = await Future.wait([
        _taskService.getMyPostedTasks(),
        _taskService.getMyTasks(),
      ]);

      final postedRes = results[0];
      final tasksRes = results[1];

      debugPrint(">>> MY POSTED RESPONSE: $postedRes");
      debugPrint(">>> MY TASKS RESPONSE: $tasksRes");

      _postedTasks = List<Map<String, dynamic>>.from(postedRes['postedTasks'] ?? []);
      
      _ongoingTasks = List<Map<String, dynamic>>.from(
        tasksRes['ongoingTasks'] ?? [],
      );
      
      _completedTasks = List<Map<String, dynamic>>.from(
        tasksRes['completedTasks'] ?? [],
      );
    } catch (e) {
      debugPrint("fetchMyTasks error: $e");
      _postedTasks = [];
      _ongoingTasks = [];
      _completedTasks = [];
    } finally {
      _isMyTasksLoading = false;
      notifyListeners();
    }
  }

  /// Apply for task — updates local task state immediately
  Future<bool> applyForTask(String taskId) async {
    try {
      await _taskService.applyForTask(taskId: taskId);

      _markApplied(taskId);
      return true;
    } on ApiException catch (e) {
      // Server returns 400 "Already applied" when user applies again.
      // Treat this as success so the button flips to "Applied" and is disabled.
      if (e.message == 'Already applied') {
        debugPrint("applyForTask: user already applied — marking locally");
        _markApplied(taskId);
        return true;
      }
      debugPrint("applyForTask error: $e");
      return false;
    } catch (e) {
      debugPrint("applyForTask error: $e");
      return false;
    }
  }

  /// Marks a task as applied in the local feed cache.
  void _markApplied(String taskId) {
    _tasks = _tasks.map((t) {
      if ((t['_id'] ?? t['id']) == taskId) {
        return {...t, 'hasApplied': true};
      }
      return t;
    }).toList();
    notifyListeners();
  }

  /// Assign task — updates status to assigned in local feed
  Future<bool> assignTask(String taskId, String applicantId) async {
    try {
      await _taskService.assignTask(taskId: taskId, applicantId: applicantId);

      _tasks = _tasks.map((t) {
        if ((t['_id'] ?? t['id']) == taskId) {
          return {...t, 'status': 'assigned'};
        }
        return t;
      }).toList();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("assignTask error: $e");
      return false;
    }
  }

  /// Fetch applicants for a specific task
  Future<List<Map<String, dynamic>>> fetchApplicants(String taskId) async {
    try {
      final res = await _taskService.getTaskApplicants(taskId);
      final applicants = List<Map<String, dynamic>>.from(res['applicants'] ?? []);
      return applicants;
    } catch (e) {
      debugPrint("fetchApplicants error: $e");
      return [];
    }
  }
}
