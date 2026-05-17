import 'package:anywork_frontend/core/services/auth_service.dart';
import 'package:anywork_frontend/core/services/auth_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // XFile

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  String? _token;
  String? _userId;
  String? _name;
  String? _avatar;
  String? _skill;

  bool _isLoading = false;

  /// =====================
  /// GETTERS
  /// =====================
  String? get token => _token;
  String? get userId => _userId;
  String get name => _name ?? "User";
  String? get avatar => _avatar;
  String? get skill => _skill;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _token != null;

  /// =====================
  /// INIT AUTH (CALL ON APP START)
  /// =====================
  Future<void> initializeAuth() async {
    _token = await AuthStorage.getToken();
    _userId = await AuthStorage.getUserId();

    if (_token != null) {
      await fetchMe();
    }

    notifyListeners();
  }

  /// =====================
  /// FETCH LOGGED IN USER
  /// =====================
  Future<void> fetchMe() async {
    try {
      final res = await _authService.getMe();
      final user = res['user'];

      if (user == null) return;

      _userId = user['_id'] ?? user['id'];
      _name = user['name'];
      _avatar = user['avatar'];
      _skill = user['skill'];

      notifyListeners();
    } catch (e) {
      debugPrint("fetchMe error: $e");
    }
  }

  /// =====================
  /// LOGIN
  /// =====================
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final res = await _authService.login(email: email, password: password);

      final user = res['user'];

      _token = res['token'];
      _userId = user['_id'] ?? user['id'];

      await AuthStorage.saveSession(token: _token!, userId: _userId!);

      await fetchMe();

      return true;
    } catch (e) {
      debugPrint("login error: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// =====================
  /// UPDATE PROFILE
  /// =====================
  // XFile works on web + mobile. dart:io File does not work on web.
  Future<bool> updateProfile({
    String? name,
    String? skill,
    XFile? imageFile, // ← changed from File to XFile
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.updateProfile(
        name: name,
        skill: skill,
        imageFile: imageFile,
      );

      await fetchMe();

      return true;
    } catch (e) {
      debugPrint("updateProfile error: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// =====================
  /// LOGOUT
  /// =====================
  Future<void> logout() async {
    await AuthStorage.clearSession();

    _token = null;
    _userId = null;
    _name = null;
    _avatar = null;
    _skill = null;

    notifyListeners();
  }

  /// =====================
  /// CHANGE PASSWORD
  /// =====================
  Future<void> changePassword(String current, String newPass) async {
    await _authService.changePassword(
      currentPassword: current,
      newPassword: newPass,
    );
  }
}
