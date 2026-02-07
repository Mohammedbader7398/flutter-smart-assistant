import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  // Keys
  static const String _kIsLoggedIn = 'is_logged_in';
  static const String _kName = 'user_name';
  static const String _kPhone = 'user_phone';
  static const String _kEmail = 'user_email';
  static const String _kAge = 'user_age';

  /// Save login flag
  static Future<void> setLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kIsLoggedIn, value);
  }

  /// Get login flag
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kIsLoggedIn) ?? false;
  }

  /// Save user basic data
  static Future<void> saveUser({
    required String name,
    required String phone,
    required String email,
    required int age,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kName, name.trim());
    await prefs.setString(_kPhone, phone.trim());
    await prefs.setString(_kEmail, email.trim());
    await prefs.setInt(_kAge, age);
  }

  /// Read user basic data
  static Future<Map<String, dynamic>> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString(_kName) ?? '',
      'phone': prefs.getString(_kPhone) ?? '',
      'email': prefs.getString(_kEmail) ?? '',
      'age': prefs.getInt(_kAge) ?? 0,
    };
  }

  /// Update partial data (optional helper)
  static Future<void> updateUser({
    String? name,
    String? phone,
    String? email,
    int? age,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (name != null) await prefs.setString(_kName, name.trim());
    if (phone != null) await prefs.setString(_kPhone, phone.trim());
    if (email != null) await prefs.setString(_kEmail, email.trim());
    if (age != null) await prefs.setInt(_kAge, age);
  }

  /// Logout: clear user info + login flag
  static Future<void> clearUser() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_kIsLoggedIn, false); // 👈 أوضح وأأمن
  await prefs.remove(_kName);
  await prefs.remove(_kPhone);
  await prefs.remove(_kEmail);
  await prefs.remove(_kAge);
}

}
