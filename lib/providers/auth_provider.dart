import 'package:flutter/material.dart';
import '../core/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoggedIn = false;
  bool _isLoading = false;
  // 1. Added a flag to track if this is the user's first login
  bool _isFirstLogin = false;
  Map<String, String> _userProfile = {};

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  bool get isFirstLogin => _isFirstLogin; // 2. Exposed getter for the UI
  Map<String, String> get userProfile => _userProfile;

  Future<void> checkLoginStatus() async {
    _isLoading = true;
    notifyListeners();

    _isLoggedIn = await _authService.isLoggedIn();
    if (_isLoggedIn) {
      _userProfile = await _authService.getUserProfile();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    // Reset flag on every fresh login attempt
    _isFirstLogin = false;

    final success = await _authService.login(email, password);
    if (success) {
      // 3. Query your backend/service to see if this is the user's first time.
      // NOTE: This assumes your AuthService handles this check (e.g., checks a 'isNew' flag or if a profile is incomplete).
      final firstTime = await _authService.checkIfFirstLogin();

      if (firstTime) {
        _isFirstLogin = true;
        _isLoggedIn = false; // Intentionally block the active session state

        // Optional: Call logout immediately if your backend logs them in
        // automatically but your business logic requires blocking them.
        await _authService.logout();
      } else {
        _isLoggedIn = true;
        _userProfile = await _authService.getUserProfile();
      }
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String address,
  }) async {
    _isLoading = true;
    notifyListeners();

    final success = await _authService.register(name, email, password, phone, address);
    if (success) {
      _isLoggedIn = true;
      _userProfile = await _authService.getUserProfile();
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }

  Future<bool> updateProfile({
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    _isLoading = true;
    notifyListeners();

    final success = await _authService.updateProfile(name, email, phone, address);
    if (success) {
      _userProfile = {
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
      };
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await _authService.logout();
    _isLoggedIn = false;
    _isFirstLogin = false; // Reset flag on logout
    _userProfile = {};

    _isLoading = false;
    notifyListeners();
  }
}