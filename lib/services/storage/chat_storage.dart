import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ChatStorage {
  static const _key = 'chat_history_v2';

  static Future<void> save(List<Map<String, dynamic>> list) async {
    final prefs = await SharedPreferences.getInstance();
    final encodedList = list.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList(_key, encodedList);
  }

  static Future<List<Map<String, dynamic>>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_key);
    if (rawList == null || rawList.isEmpty) return [];

    final decoded = <Map<String, dynamic>>[];
    for (final item in rawList) {
      try {
        decoded.add(Map<String, dynamic>.from(jsonDecode(item)));
      } catch (_) {
        // تجاهل أي عنصر خربان
      }
    }
    return decoded;
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
