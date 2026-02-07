import 'package:flutter/material.dart';

import '../data/models/chat_message.dart';
import 'chat_provider.dart';
import 'journal_provider.dart';
import 'schedule_provider.dart';

class AnalyticsProvider extends ChangeNotifier {
  // ===== ALL TIME =====
  int totalMessages = 0;
  int userMessages = 0;
  int aiMessages = 0;

  int journalCount = 0;
  DateTime? lastJournalDate;

  int scheduleCount = 0;

  // ===== WEEK (7 days) =====
  int weekTotalMessages = 0;
  int weekJournals = 0;
  int weekSchedules = 0;

  Map<String, int> weekChatByDay = {};
  Map<String, int> weekJournalsByDay = {};
  Map<String, int> weekSchedulesByDay = {};

  // ===== MONTH (30 days) =====
  int monthTotalMessages = 0;
  int monthJournals = 0;
  int monthSchedules = 0;

  // تجميع 30 يوم إلى 5 مجموعات (كل 6 أيام تقريبًا) لعرض مخطط واضح
  // index 0..4
  List<int> monthChatBuckets = List.filled(5, 0);
  List<int> monthJournalBuckets = List.filled(5, 0);
  List<int> monthScheduleBuckets = List.filled(5, 0);

  // ===== Upcoming schedules =====
  int upcomingSchedules = 0;

  void load({
    required ChatProvider chat,
    required JournalProvider journal,
    required ScheduleProvider schedule,
  }) {
    final now = DateTime.now();
    final weekStart = now.subtract(const Duration(days: 6));
    final monthStart = now.subtract(const Duration(days: 29));

    // ---- ALL TIME ----
    totalMessages = chat.messages.length;
    userMessages =
        chat.messages.where((m) => m.sender == MessageSender.user).length;
    aiMessages = chat.messages.where((m) => m.sender == MessageSender.ai).length;

    journalCount = journal.journals.length;
    lastJournalDate =
        journal.journals.isNotEmpty ? journal.journals.last.createdAt : null;

    scheduleCount = schedule.items.length;

    // ---- Upcoming (enabled + future) ----
    upcomingSchedules = schedule.items
        .where((s) => s.enabled && s.dateTime.isAfter(now))
        .length;

    // ---- Reset week ----
    weekTotalMessages = 0;
    weekJournals = 0;
    weekSchedules = 0;

    weekChatByDay = _initDaysMap(now, 7);
    weekJournalsByDay = _initDaysMap(now, 7);
    weekSchedulesByDay = _initDaysMap(now, 7);

    // ---- Reset month ----
    monthTotalMessages = 0;
    monthJournals = 0;
    monthSchedules = 0;

    monthChatBuckets = List.filled(5, 0);
    monthJournalBuckets = List.filled(5, 0);
    monthScheduleBuckets = List.filled(5, 0);

    // ---- WEEK/MONTH: Chat ----
    for (final m in chat.messages) {
      if (_inRange(m.time, weekStart, now)) {
        weekTotalMessages++;
        final key = _dayKey(m.time);
        weekChatByDay[key] = (weekChatByDay[key] ?? 0) + 1;
      }
      if (_inRange(m.time, monthStart, now)) {
        monthTotalMessages++;
        monthChatBuckets[_bucketIndex(m.time, monthStart)]++;
      }
    }

    // ---- WEEK/MONTH: Journals ----
    for (final j in journal.journals) {
      if (_inRange(j.createdAt, weekStart, now)) {
        weekJournals++;
        final key = _dayKey(j.createdAt);
        weekJournalsByDay[key] = (weekJournalsByDay[key] ?? 0) + 1;
      }
      if (_inRange(j.createdAt, monthStart, now)) {
        monthJournals++;
        monthJournalBuckets[_bucketIndex(j.createdAt, monthStart)]++;
      }
    }

    // ---- WEEK/MONTH: Schedules ----
    for (final s in schedule.items) {
      if (_inRange(s.dateTime, weekStart, now)) {
        weekSchedules++;
        final key = _dayKey(s.dateTime);
        weekSchedulesByDay[key] = (weekSchedulesByDay[key] ?? 0) + 1;
      }
      if (_inRange(s.dateTime, monthStart, now)) {
        monthSchedules++;
        monthScheduleBuckets[_bucketIndex(s.dateTime, monthStart)]++;
      }
    }

    notifyListeners();
  }

  // 30 يوم -> 5 مجموعات (كل مجموعة 6 أيام تقريبًا)
  int _bucketIndex(DateTime dt, DateTime monthStart) {
    final d0 = DateTime(monthStart.year, monthStart.month, monthStart.day);
    final d1 = DateTime(dt.year, dt.month, dt.day);
    final diff = d1.difference(d0).inDays.clamp(0, 29);
    return (diff ~/ 6).clamp(0, 4);
  }

  bool _inRange(DateTime dt, DateTime start, DateTime end) {
    final d = DateTime(dt.year, dt.month, dt.day);
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    return (d.isAfter(s) || d.isAtSameMomentAs(s)) &&
        (d.isBefore(e) || d.isAtSameMomentAs(e));
  }

  String _dayKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Map<String, int> _initDaysMap(DateTime now, int days) {
    final map = <String, int>{};
    for (int i = days - 1; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      map[_dayKey(day)] = 0;
    }
    return map;
  }
}