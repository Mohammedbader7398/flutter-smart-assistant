import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class GroqChatApi {
  // ما نضع أي سر هنا.
  // في التشغيل: مرّر المفتاح عبر --dart-define=GROQ_API_KEY=...
  static const String _baseUrl =
      'https://api.groq.com/openai/v1/chat/completions';

  static const String _model = 'llama-3.1-8b-instant';

  static String get _apiKey {
    const key = String.fromEnvironment('GROQ_API_KEY');
    return key;
  }

  static Future<String> chat({
    required List<Map<String, String>> messages,
  }) async {
    final key = _apiKey;
    if (key.isEmpty) {
      throw Exception(
        'Missing GROQ_API_KEY. Run with --dart-define=GROQ_API_KEY=YOUR_KEY',
      );
    }

    final res = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Authorization': 'Bearer $key',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': _model,
        'messages': messages,
        'temperature': 0.7,
        'max_tokens': 512,
      }),
    );

    if (res.statusCode != 200) {
      if (kDebugMode) {
        // مفيد أثناء التطوير
        debugPrint('Groq error: ${res.statusCode} ${res.body}');
      }
      throw Exception('Groq API ${res.statusCode}: ${res.body}');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return (data['choices'][0]['message']['content'] as String).trim();
  }
}
