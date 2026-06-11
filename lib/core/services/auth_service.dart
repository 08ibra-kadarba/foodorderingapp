import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserName = 'user_name';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserPhone = 'user_phone';
  static const String _keyUserAddress = 'user_address';

  // 1. Added a key to keep track of historical login states
  static const String _keyHasLoggedInBefore = 'has_logged_in_before';

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  Future<Map<String, String>> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString(_keyUserName) ?? '',
      'email': prefs.getString(_keyUserEmail) ?? '',
      'phone': prefs.getString(_keyUserPhone) ?? '',
      'address': prefs.getString(_keyUserAddress) ?? '',
    };
  }

  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 600)); // Simulate api delay
    // Mock login validation: any email with a password longer than 5 chars succeeds
    if (email.contains('@') && password.length >= 6) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, true);
      // If no name is set, default it
      if (prefs.getString(_keyUserName) == null) {
        await prefs.setString(_keyUserName, '');
        await prefs.setString(_keyUserEmail, email);
        await prefs.setString(_keyUserPhone, '');
        await prefs.setString(_keyUserAddress, '');
      }
      return true;
    }
    return false;
  }

  // 2. Added checking method required by your AuthProvider
  Future<bool> checkIfFirstLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final hasLoggedInBefore = prefs.getBool(_keyHasLoggedInBefore) ?? false;

    if (!hasLoggedInBefore) {
      // It is their first time! Set flag to true so their NEXT attempt works normally.
      await prefs.setBool(_keyHasLoggedInBefore, true);
      return true;
    }

    return false; // Not their first login
  }

  Future<bool> register(String name, String email, String password, String phone, String address) async {
    await Future.delayed(const Duration(milliseconds: 800)); // Simulate api delay
    if (name.isNotEmpty && email.contains('@') && password.length >= 6) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, true);
      await prefs.setString(_keyUserName, name);
      await prefs.setString(_keyUserEmail, email);
      await prefs.setString(_keyUserPhone, phone);
      await prefs.setString(_keyUserAddress, address);

      // If they register an account, we automatically flag them as having accessed the app
      // so they don't get blocked by the first-login gate if they are redirected to home.
      await prefs.setBool(_keyHasLoggedInBefore, true);

      return true;
    }
    return false;
  }

  Future<bool> updateProfile(String name, String email, String phone, String address) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserName, name);
    await prefs.setString(_keyUserEmail, email);
    await prefs.setString(_keyUserPhone, phone);
    await prefs.setString(_keyUserAddress, address);
    return true;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, false);
  }
}