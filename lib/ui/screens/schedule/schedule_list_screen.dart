import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/schedule_provider.dart';
import '../../../data/models/schedule_model.dart';
import '../../../services/notifications/notifications_service.dart';
import 'schedule_editor_screen.dart';

enum ScheduleFilter { all, today, week, medication, prayer, general }

class ScheduleListScreen extends StatefulWidget {
  static const routeName = '/schedules';
  const ScheduleListScreen({super.key});

  @override
  State<ScheduleListScreen> createState() => _ScheduleListScreenState();
}

class _ScheduleListScreenState extends State<ScheduleListScreen> {
  ScheduleFilter _filter = ScheduleFilter.all;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<ScheduleProvider>().load());
  }

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _openEditor({ScheduleModel? item}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ScheduleEditorScreen(editItem: item)),
    );

    if (!mounted) return;
    await context.read<ScheduleProvider>().load();
  }

  Future<void> _testNowNotification() async {
    await NotificationsService.instance.showNow(
      id: 111,
      title: 'اختبار إشعار الآن',
      body: 'إذا ظهر هذا فالإشعارات شغالة ✅',
    );
    if (!mounted) return;
    _snack(context, '🔔 تم إرسال إشعار اختبار الآن');
  }

  Future<void> _testAfterOneMinute() async {
    final dt = DateTime.now().add(const Duration(minutes: 1));
    await NotificationsService.instance.schedule(
      id: 112,
      title: 'اختبار منبّه بعد دقيقة',
      body: 'إذا ظهر هذا فجدولة المنبّه شغالة ✅',
      dateTime: dt,
    );
    if (!mounted) return;
    _snack(context, '⏰ تم ضبط اختبار بعد دقيقة');
  }

  // ---------- Helpers ----------
  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isInNextDays(DateTime dt, int days) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(Duration(days: days));
    final d = DateTime(dt.year, dt.month, dt.day);
    return (d.isAfter(start) || d.isAtSameMomentAs(start)) && d.isBefore(end);
  }

  List<ScheduleModel> _applyFilter(List<ScheduleModel> items) {
    final now = DateTime.now();

    switch (_filter) {
      case ScheduleFilter.today:
        return items.where((s) => _isSameDay(s.dateTime, now)).toList();
      case ScheduleFilter.week:
        return items.where((s) => _isInNextDays(s.dateTime, 7)).toList();
      case ScheduleFilter.medication:
        return items.where((s) => s.type == 'medication').toList();
      case ScheduleFilter.prayer:
        return items.where((s) => s.type == 'prayer').toList();
      case ScheduleFilter.general:
        return items.where((s) => s.type == 'general').toList();
      case ScheduleFilter.all:
      default:
        return items;
    }
  }

  ({List<ScheduleModel> late, List<ScheduleModel> today, List<ScheduleModel> upcoming})
      _categorize(List<ScheduleModel> items) {
    final now = DateTime.now();
    final late = <ScheduleModel>[];
    final today = <ScheduleModel>[];
    final upcoming = <ScheduleModel>[];

    for (final s in items) {
      if (s.dateTime.isBefore(now) && !_isSameDay(s.dateTime, now)) {
        late.add(s);
      } else if (_isSameDay(s.dateTime, now)) {
        today.add(s);
      } else if (s.dateTime.isAfter(now)) {
        upcoming.add(s);
      } else {
        // نفس اللحظة تقريبًا
        today.add(s);
      }
    }

    late.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    today.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    upcoming.sort((a, b) => a.dateTime.compareTo(b.dateTime));

    return (late: late, today: today, upcoming: upcoming);
  }

  String _smartSummary(List<ScheduleModel> allItems) {
    final now = DateTime.now();
    final todayCount = allItems.where((s) => _isSameDay(s.dateTime, now)).length;
    final weekCount = allItems.where((s) => _isInNextDays(s.dateTime, 7)).length;
    final upcomingEnabled = allItems.where((s) => s.enabled && s.dateTime.isAfter(now)).length;

    return '📌 لديك $todayCount مواعيد اليوم، و $weekCount خلال 7 أيام. (القادمة المفعلة: $upcomingEnabled)';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ScheduleProvider>();
    final filtered = _applyFilter(p.items);
    final groups = _categorize(filtered);

    return Scaffold(
      appBar: AppBar(
        title: const Text('مواعيدي'),
        actions: [
          IconButton(
            tooltip: 'اختبار إشعار الآن',
            onPressed: _testNowNotification,
            icon: const Icon(Icons.notifications_active_outlined),
          ),
          IconButton(
            tooltip: 'اختبار منبّه بعد دقيقة',
            onPressed: _testAfterOneMinute,
            icon: const Icon(Icons.alarm_add_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(),
        child: const Icon(Icons.add),
      ),
      body: p.loading
          ? const Center(child: CircularProgressIndicator())
          : p.items.isEmpty
              ? const Center(child: Text('لا توجد مواعيد بعد 📅'))
              : Column(
                  children: [
                    // ✅ فلاتر سريعة
                    SizedBox(
                      height: 54,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        children: [
                          _chip('الكل', ScheduleFilter.all),
                          _chip('اليوم', ScheduleFilter.today),
                          _chip('الأسبوع', ScheduleFilter.week),
                          _chip('دواء', ScheduleFilter.medication),
                          _chip('صلاة', ScheduleFilter.prayer),
                          _chip('عام', ScheduleFilter.general),
                        ],
                      ),
                    ),

                    // ✅ رسالة ذكية
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: Text(
                          _smartSummary(p.items),
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ),

                    // ✅ القائمة مع التصنيف
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(12),
                        children: [
                          if (groups.late.isNotEmpty) ...[
                            _sectionTitle('🔴 متأخرة'),
                            ...groups.late.map((s) => _ScheduleCard(
                                  item: s,
                                  onTap: () => _openEditor(item: s),
                                  onMessage: (msg) => _snack(context, msg),
                                )),
                            const SizedBox(height: 12),
                          ],
                          if (groups.today.isNotEmpty) ...[
                            _sectionTitle('🟢 اليوم'),
                            ...groups.today.map((s) => _ScheduleCard(
                                  item: s,
                                  onTap: () => _openEditor(item: s),
                                  onMessage: (msg) => _snack(context, msg),
                                )),
                            const SizedBox(height: 12),
                          ],
                          if (groups.upcoming.isNotEmpty) ...[
                            _sectionTitle('🔵 قادمة'),
                            ...groups.upcoming.map((s) => _ScheduleCard(
                                  item: s,
                                  onTap: () => _openEditor(item: s),
                                  onMessage: (msg) => _snack(context, msg),
                                )),
                          ],
                          if (groups.late.isEmpty &&
                              groups.today.isEmpty &&
                              groups.upcoming.isEmpty)
                            const Center(child: Text('لا توجد نتائج لهذا الفلتر')),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _chip(String label, ScheduleFilter f) {
    final selected = _filter == f;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _filter = f),
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  final ScheduleModel item;
  final VoidCallback onTap;
  final void Function(String msg) onMessage;

  const _ScheduleCard({
    required this.item,
    required this.onTap,
    required this.onMessage,
  });

  IconData _icon(String type) {
    switch (type) {
      case 'medication':
        return Icons.medication;
      case 'prayer':
        return Icons.mosque;
      default:
        return Icons.event;
    }
  }

  String _formatDateTime(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d  $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.read<ScheduleProvider>();

    return Card(
      child: ListTile(
        leading: Icon(_icon(item.type)),
        title: Text(item.title),
        subtitle: Text(_formatDateTime(item.dateTime)),
        trailing: Switch(
          value: item.enabled,
          onChanged: (v) async {
            final err = await p.toggleEnabled(item, v);
            if (err != null) {
              onMessage(err);
              return;
            }
            onMessage(v ? '✅ تم تفعيل المنبّه' : '⛔ تم إيقاف المنبّه');
          },
        ),
        onTap: onTap,
        onLongPress: () async {
          final ok = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('حذف الموعد'),
              content: const Text('هل أنت متأكد؟'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('حذف'),
                ),
              ],
            ),
          );

          if (ok == true && item.id != null) {
            await p.delete(item.id!);
            onMessage('🗑️ تم حذف الموعد');
          }
        },
      ),
    );
  }
}