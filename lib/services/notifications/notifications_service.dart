import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationsService {
  NotificationsService._();
  static final NotificationsService instance = NotificationsService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // ⚠️ إذا كنت أنشأت القناة سابقًا بدون صوت، غيّر الـ id (مثلاً: rafiqy_alarm_channel_v2)
  static const String _channelId = 'rafiqy_alarm_channel_v2';
  static const String _channelName = 'Rafiqy Alarm';
  static const String _channelDesc = 'Alarm reminders with sound';

  Future<void> init() async {
    tz.initializeTimeZones();
    await _configureLocalTimeZone();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();

    const settings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(settings);

    if (Platform.isAndroid) {
      await _createAndroidChannel();
      await _requestAndroidPermissionIfNeeded();
      await _requestExactAlarmPermissionIfPossible();
    }
  }

  Future<void> _configureLocalTimeZone() async {
    try {
      final String timeZoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (_) {
      // fallback: tz.local يبقى الافتراضي
    }
  }

  Future<void> _createAndroidChannel() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDesc,
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    await android?.createNotificationChannel(channel);
  }

  Future<void> _requestAndroidPermissionIfNeeded() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
  }

  // بعض أجهزة سامسونج تحتاجها/أو تفعيلها يدويًا من Special access
  Future<void> _requestExactAlarmPermissionIfPossible() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    try {
      // قد لا تكون مدعومة في كل الإصدارات
      // ignore: deprecated_member_use
      await android?.requestExactAlarmsPermission();
    } catch (_) {}
  }

  NotificationDetails _details() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        fullScreenIntent: true,
        category: AndroidNotificationCategory.alarm,
        visibility: NotificationVisibility.public,
        ticker: 'Rafiqy Alarm',
      ),
      iOS: DarwinNotificationDetails(
        presentSound: true,
        presentAlert: true,
        presentBadge: true,
      ),
    );
  }

  Future<void> showNow({
    required int id,
    required String title,
    required String body,
  }) async {
    await _plugin.show(id, title, body, _details());
  }

  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime dateTime,
  }) async {
    // ✅ لو الوقت في الماضي/قريب جدًا نخليه بعد دقيقة
    final now = DateTime.now();
    DateTime safeTime = dateTime;
    if (!safeTime.isAfter(now.add(const Duration(seconds: 5)))) {
      safeTime = now.add(const Duration(minutes: 1));
    }

    final when = tz.TZDateTime.from(safeTime, tz.local);

    // ✅ Try exact first
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        when,
        _details(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: null,
      );
      return;
    } catch (_) {
      // ignore and fallback
    }

    // ✅ Fallback: inexact (يشتغل غالبًا حتى لو exact ممنوع)
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      when,
      _details(),
      androidScheduleMode: AndroidScheduleMode.inexact,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: null,
    );
  }

  Future<void> cancel(int id) async {
    await _plugin.cancel(id);
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}
