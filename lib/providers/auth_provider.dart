import 'package:flutter/material.dart';
import '../services/storage/prefs_service.dart';
    //أي تغيير داخله يمكن أن يُخبر الواجهةnotifyListeners
class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isLoading = false;

  String _name = '';
  String _phone = '';
  String _email = '';
  int _age = 0;

  // Getters
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;

  String get name => _name;
  String get phone => _phone;
  String get email => _email;
  int get age => _age;

  /// Call this once at app start to load login state + user data
  Future<void> init() async {
    _isLoggedIn = await PrefsService.isLoggedIn();
    if (_isLoggedIn) {
      await loadUser();
    }
    notifyListeners();
  }

  Future<void> loadUser() async {
    final user = await PrefsService.getUser();
    _name = (user['name'] ?? '') as String;
    _phone = (user['phone'] ?? '') as String;
    _email = (user['email'] ?? '') as String;
    _age = (user['age'] ?? 0) as int;
    notifyListeners();
  }

  /// ✅ NEW: Update profile data (for ProfileScreen)
  /// Returns null if success, or error message if failed
  Future<String?> updateProfile({
    required String name,
    required String email,
    required String phone,
    required int age,
  }) async {
    // لو المستخدم مش مسجل دخول، ما نخرب
    if (!_isLoggedIn) return 'يجب تسجيل الدخول أولاً';

    // validation بسيط (نفس اللي عند login)
    final err = _validateInputs(
      name: name,
      phone: phone,
      email: email,
      ageText: age.toString(),
    );
    if (err != null) return err;

    _setLoading(true);

    try {
      await PrefsService.saveUser(
        name: name.trim(),
        phone: phone.trim(),
        email: email.trim(),
        age: age,
      );

      _name = name.trim();
      _phone = phone.trim();
      _email = email.trim();
      _age = age;

      _setLoading(false);
      notifyListeners();
      return null;
    } catch (_) {
      _setLoading(false);
      return 'حدث خطأ أثناء حفظ بيانات الحساب';
    }
  }

  /// Local register/login (same flow) - store user and mark logged in
  /// Returns null if success, or an error message if failed
  Future<String?> loginOrRegister({
    required String name,
    required String phone,
    required String email,
    required String ageText,
  }) async {
    final err = _validateInputs(
      name: name,
      phone: phone,
      email: email,
      ageText: ageText,
    );
    if (err != null) return err;

    _setLoading(true);

    try {
      final age = int.parse(ageText);

      await PrefsService.saveUser(
        name: name.trim(),
        phone: phone.trim(),
        email: email.trim(),
        age: age,
      );
      await PrefsService.setLoggedIn(true);

      _isLoggedIn = true;
      _name = name.trim();
      _phone = phone.trim();
      _email = email.trim();
      _age = age;

      _setLoading(false);
      notifyListeners();
      return null;
    } catch (_) {
      _setLoading(false);
      return 'حدث خطأ أثناء حفظ البيانات، حاول مرة أخرى.';
    }
  }

  Future<void> logout() async {
    await PrefsService.clearUser();
    await PrefsService.setLoggedIn(false);

    _isLoggedIn = false;
    _name = '';
    _phone = '';
    _email = '';
    _age = 0;

    notifyListeners();
  }

  // Helpers
  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  String? _validateInputs({
    required String name,
    required String phone,
    required String email,
    required String ageText,
  }) {
    if (name.trim().isEmpty) return 'الاسم مطلوب';
    if (phone.trim().isEmpty) return 'رقم الهاتف مطلوب';

    final phoneDigits = RegExp(r'^\d{7,15}$');
    if (!phoneDigits.hasMatch(phone.trim())) {
      return 'رقم الهاتف غير صحيح';
    }

    if (email.trim().isEmpty) return 'البريد الإلكتروني مطلوب';
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(email.trim())) {
      return 'البريد الإلكتروني غير صحيح';
    }

    if (ageText.trim().isEmpty) return 'العمر مطلوب';
    final age = int.tryParse(ageText.trim());
    if (age == null) return 'العمر يجب أن يكون رقمًا';
    if (age < 10 || age > 100) return 'العمر يجب أن يكون بين 10 و 100';

    return null;
  }
}
