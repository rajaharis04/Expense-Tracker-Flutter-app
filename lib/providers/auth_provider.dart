// ============================================================
// AUTH PROVIDER — Manages authentication state using Provider
// Persists login session using SharedPreferences
// ============================================================

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  // ── State ─────────────────────────────────────────────────
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isInitialized = false;

  // ── SharedPreferences key ─────────────────────────────────
  static const String _userIdKey = 'logged_in_user_id';

  // ── Getters ───────────────────────────────────────────────
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;
  bool get isInitialized => _isInitialized;

  // ── Initialize: restore session on app startup ────────────
  Future<void> initializeAuth() async {
    _setLoading(true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUserId = prefs.getString(_userIdKey);

      if (savedUserId != null) {
        final user = await _authService.getUserById(savedUserId);
        _currentUser = user;
      }
    } catch (e) {
      // Session restore failed — user will need to login again
      _currentUser = null;
    } finally {
      _isInitialized = true;
      _setLoading(false);
    }
  }

  // ── Register ──────────────────────────────────────────────
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _clearError();
    _setLoading(true);

    try {
      final user = await _authService.register(
        name: name,
        email: email,
        password: password,
      );
      _currentUser = user;
      await _saveSession(user.id);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Login ─────────────────────────────────────────────────
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _clearError();
    _setLoading(true);

    try {
      final user = await _authService.login(
        email: email,
        password: password,
      );
      _currentUser = user;
      await _saveSession(user.id);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Logout ────────────────────────────────────────────────
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    _currentUser = null;
    notifyListeners();
  }

  // ── Private helpers ───────────────────────────────────────
  Future<void> _saveSession(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, userId);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }
}
