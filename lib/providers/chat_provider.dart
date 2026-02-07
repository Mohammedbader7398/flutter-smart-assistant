import 'package:flutter/material.dart';

import '../data/models/chat_message.dart';
import '../services/ai/groq_chat_api.dart';
import '../services/storage/chat_storage.dart';

class ChatProvider extends ChangeNotifier {
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;
  bool _loadingHistory = true;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isTyping => _isTyping;
  bool get loadingHistory => _loadingHistory;

  Map<String, String> _systemPrompt() => const {
        'role': 'system',
        'content':
            'You are a helpful general-purpose assistant. Answer clearly. If the user asks in Arabic, respond in Arabic.',
      };

  ChatProvider() {
    _init();
  }

  Future<void> _init() async {
    _loadingHistory = true;
    notifyListeners();

    final stored = await ChatStorage.load();

    if (stored.isNotEmpty) {
      _messages
        ..clear()
        ..addAll(stored.map((e) => ChatMessage.fromJson(e)));
    } else {
      _messages.add(
        ChatMessage(
          text: 'مرحبًا 👋 أنا مساعد عام مثل ChatGPT. اسألني أي شيء.',
          sender: MessageSender.ai,
          time: DateTime.now(),
        ),
      );
      await _persist();
    }

    _loadingHistory = false;
    notifyListeners();
  }

  Future<void> send(String text) async {
    final msg = text.trim();
    if (msg.isEmpty) return;

    _messages.add(ChatMessage(
      text: msg,
      sender: MessageSender.user,
      time: DateTime.now(),
    ));
    notifyListeners();
    await _persist();

    _setTyping(true);

    try {
      final apiMessages = <Map<String, String>>[
        _systemPrompt(),
        ..._messages.map((m) => {
              'role': m.sender == MessageSender.user ? 'user' : 'assistant',
              'content': m.text,
            }),
      ];

      final reply = await GroqChatApi.chat(messages: apiMessages);

      _messages.add(ChatMessage(
        text: reply,
        sender: MessageSender.ai,
        time: DateTime.now(),
      ));

      await _persist();
    } catch (e) {
      _messages.add(ChatMessage(
        text: '⚠️ تعذر الاتصال الآن. حاول مرة أخرى.\n$e',
        sender: MessageSender.ai,
        time: DateTime.now(),
      ));
      await _persist();
    } finally {
      _setTyping(false);
    }

    notifyListeners();
  }

  /// ✅ مسح كامل (نستخدمه فقط عند اختيار "مسح المحادثة بالكامل")
  Future<void> clear() async {
    _messages
      ..clear()
      ..add(ChatMessage(
        text: 'تم مسح المحادثة ✅ ابدأ من جديد.',
        sender: MessageSender.ai,
        time: DateTime.now(),
      ));

    await ChatStorage.clear();
    await _persist();
    notifyListeners();
  }

  /// ✅ حذف رسالة واحدة فقط (بدون حذف كامل المحادثة)
  Future<void> deleteMessageAt(int index) async {
    if (index < 0 || index >= _messages.length) return;

    // لا نحذف رسالة الترحيب الأولى (اختياري)
    if (index == 0) return;

    _messages.removeAt(index);
    await _persist();
    notifyListeners();
  }

  /// ✅ حذف آخر N رسائل (مثل آخر 1 أو آخر 10)
  Future<void> deleteLast(int count) async {
    if (_messages.length <= 1) return; // فقط الترحيب

    final removable = _messages.length - 1; // بدون الترحيب
    final toRemove = count.clamp(1, removable);

    _messages.removeRange(_messages.length - toRemove, _messages.length);
    await _persist();
    notifyListeners();
  }

  /// ✅ استدعها من الشاشة عند الخروج لضمان الحفظ
  Future<void> forceSave() async {
    await _persist();
  }

  Future<void> _persist() async {
    final list = _messages.map((m) => m.toJson()).toList();
    await ChatStorage.save(list);
  }

  void _setTyping(bool v) {
    _isTyping = v;
    notifyListeners();
  }
}
