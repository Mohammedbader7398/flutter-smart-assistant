import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/settings_provider.dart';
import '../../../providers/chat_provider.dart';
import '../../../providers/schedule_provider.dart';

class SettingsScreen extends StatelessWidget {
  static const routeName = '/settings';
  const SettingsScreen({super.key});

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _confirm(
    BuildContext context, {
    required String title,
    required String body,
    required Future<void> Function() onYes,
    String confirmText = 'تأكيد',
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirmText),
          ),
        ],
      ),
    );

    if (ok == true) {
      await onYes();
      if (context.mounted) _snack(context, '✅ تم التنفيذ');
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
        centerTitle: true,
      ),
      body: settings.loaded
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const _HeaderCard(),

                const SizedBox(height: 14),
                const _SectionTitle(
                  title: 'التطبيق',
                  subtitle: 'خصص الشكل والإشعارات حسب راحتك',
                ),

                _SettingsCard(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.dark_mode_outlined),
                      title: const Text('الوضع الليلي'),
                      subtitle: const Text('تفعيل/إيقاف Dark Mode'),
                      value: settings.darkMode,
                      onChanged: settings.setDarkMode,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.notifications_active_outlined),
                      title: const Text('الإشعارات'),
                      subtitle: const Text('تفعيل إشعارات المواعيد'),
                      value: settings.notificationsEnabled,
                      onChanged: (v) async {
                        await settings.setNotificationsEnabled(v);
                        if (!context.mounted) return;

                        await context
                            .read<ScheduleProvider>()
                            .setNotificationsEnabled(v);

                        _snack(context,
                            v ? '🔔 تم تفعيل الإشعارات' : '⛔ تم إيقاف الإشعارات');
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 18),
                const _SectionTitle(
                  title: 'الخصوصية والبيانات',
                  subtitle: 'تحكم ببياناتك بسهولة',
                ),

                _SettingsCard(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.delete_outline),
                      title: const Text('مسح محادثات الشات'),
                      subtitle: const Text('حذف سجل المحادثة بالكامل'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _confirm(
                        context,
                        title: 'مسح المحادثات',
                        body: 'هل تريد حذف كل محادثات الشات؟',
                        confirmText: 'مسح',
                        onYes: () => context.read<ChatProvider>().clear(),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),
                const _SectionTitle(
                  title: 'حول التطبيق',
                  subtitle: 'معلومات عامة وملاحظة مهمة',
                ),

                _SettingsCard(
                  children: const [
                    ListTile(
                      leading: Icon(Icons.info_outline),
                      title: Text('رفيقي الذكي'),
                      subtitle: Text('مساعد داعم لتسهيل الحياة اليومية'),
                    ),
                    Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.health_and_safety_outlined),
                      title: Text('تنبيه'),
                      subtitle: Text(
                        'هذا التطبيق مساعد داعم وليس أداة تشخيص طبي.',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                const _FooterNote(),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            Colors.blue.shade600,
            Colors.blue.shade400,
          ],
        ),
      ),
      child: Row(
        children: const [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white,
            child: Icon(Icons.smart_toy, color: Colors.blue),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'إعدادات رفيقي الذكي\nاضبط التطبيق كما يناسبك',
              style: TextStyle(color: Colors.white, fontSize: 14, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(color: Colors.grey.shade700)),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(children: children),
      ),
    );
  }
}

class _FooterNote extends StatelessWidget {
  const _FooterNote();

  @override
  Widget build(BuildContext context) {
    return Text(
      '© ${DateTime.now().year} رفيقي الذكي',
      textAlign: TextAlign.center,
      style: TextStyle(color: Colors.grey.shade600),
    );
  }
}
