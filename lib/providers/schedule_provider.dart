import 'package:flutter/material.dart';

import '../data/db/dao/schedule_dao.dart';
import '../data/models/schedule_model.dart';
import '../services/notifications/notifications_service.dart';

class ScheduleProvider extends ChangeNotifier {
  final ScheduleDao _dao = ScheduleDao();

  List<ScheduleModel> _items = [];
  bool _loading = false;

  List<ScheduleModel> get items => _items;
  bool get loading => _loading;

  // ✅ تحكم عام في الإشعارات (من Settings)
  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;

  Future<void> load() async {
    _setLoading(true);
    _items = await _dao.getAll();
    _setLoading(false);
  }

  /// ✅ يتم استدعاؤها من SettingsScreen
  /// - إذا أُغلقت: إلغاء كل الإشعارات
  /// - إذا فُتحت: إعادة جدولة المواعيد القادمة المفعلة
  Future<void> setNotificationsEnabled(bool v) async {
    _notificationsEnabled = v;

    // لو القائمة غير محملة (مثلاً المستخدم دخل Settings أولاً)
    if (_items.isEmpty) {
      await load();
    }

    if (!v) {
      // إلغاء كل الإشعارات
      for (final s in _items) {
        if (s.id != null) {
          await NotificationsService.instance.cancel(s.id!);
        }
      }
    } else {
      // إعادة جدولة القادمة المفعلة فقط
      final now = DateTime.now();
      for (final s in _items) {
        if (s.id != null && s.enabled && s.dateTime.isAfter(now)) {
          try {
            await NotificationsService.instance.schedule(
              id: s.id!,
              title: _titleByType(s.type),
              body: s.title.trim(),
              dateTime: s.dateTime,
            );
          } catch (_) {}
        }
      }
    }

    notifyListeners();
  }

  // ✅ Editor ينادي add(...)
  Future<String?> add({
    required String type,
    required String title,
    required String notes,
    required DateTime dateTime,
    required String repeat,
    required bool enabled,
  }) async {
    if (title.trim().isEmpty) return 'اسم الموعد مطلوب';

    final item = ScheduleModel(
      type: type,
      title: title.trim(),
      notes: notes.trim(),
      dateTime: dateTime,
      repeat: repeat,
      enabled: enabled,
    );

    // 1) حفظ في DB
    final id = await _dao.insert(item);

    // 2) تحديث القائمة
    await load();

    // 3) جدولة إشعار فقط إذا:
    //    - الموعد enabled
    //    - الإشعارات العامة مفعلة
    if (enabled && _notificationsEnabled) {
      try {
        await NotificationsService.instance.schedule(
          id: id,
          title: _titleByType(type),
          body: title.trim(),
          dateTime: dateTime,
        );
      } catch (_) {}
    }

    return null;
  }

  // ✅ Editor ينادي update(updated)
  Future<String?> update(ScheduleModel item) async {
    if (item.id == null) return 'لا يمكن تعديل عنصر بدون ID';
    if (item.title.trim().isEmpty) return 'اسم الموعد مطلوب';

    // 1) DB
    await _dao.update(item);

    // 2) UI
    await load();

    // 3) Notifications
    try {
      await NotificationsService.instance.cancel(item.id!);

      if (item.enabled && _notificationsEnabled) {
        await NotificationsService.instance.schedule(
          id: item.id!,
          title: _titleByType(item.type),
          body: item.title.trim(),
          dateTime: item.dateTime,
        );
      }
    } catch (_) {}

    return null;
  }

  Future<String?> toggleEnabled(ScheduleModel item, bool enabled) async {
    if (item.id == null) return 'لا يمكن تعديل عنصر بدون ID';

    final updated = item.copyWith(enabled: enabled);

    try {
      // 1) DB
      await _dao.update(updated);

      // 2) UI
      await load();

      // 3) Notifications
      try {
        await NotificationsService.instance.cancel(item.id!);

        if (enabled && _notificationsEnabled) {
          await NotificationsService.instance.schedule(
            id: item.id!,
            title: _titleByType(updated.type),
            body: updated.title.trim(),
            dateTime: updated.dateTime,
          );
        }
      } catch (_) {}

      return null;
    } catch (e) {
      return 'فشل التفعيل: $e';
    }
  }

  Future<void> delete(int id) async {
    await _dao.delete(id);
    await NotificationsService.instance.cancel(id);
    await load();
  }

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }

  String _titleByType(String type) {
    switch (type) {
      case 'medication':
        return 'تذكير دواء 💊';
      case 'prayer':
        return 'تذكير صلاة 🕌';
      default:
        return 'تذكير موعد 📌';
    }
  }
}