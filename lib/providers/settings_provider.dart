import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const _kDarkMode = 'dark_mode';
  static const _kNotifEnabled = 'notif_enabled';

  bool _darkMode = false;
  bool _notificationsEnabled = true;
  bool _loaded = false;

  bool get darkMode => _darkMode;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get loaded => _loaded;

  SettingsProvider() {
    load();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _darkMode = prefs.getBool(_kDarkMode) ?? false;
    _notificationsEnabled = prefs.getBool(_kNotifEnabled) ?? true;
    _loaded = true;
    notifyListeners();
  }

  Future<void> setDarkMode(bool v) async {
    _darkMode = v;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDarkMode, v);
  }

  Future<void> setNotificationsEnabled(bool v) async {
    _notificationsEnabled = v;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kNotifEnabled, v);
  }
}