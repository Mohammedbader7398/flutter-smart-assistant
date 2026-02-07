import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../profile/profile_screen.dart';

import '../../../providers/auth_provider.dart';
import '../../../providers/journal_provider.dart';
import '../../../providers/schedule_provider.dart';

import '../auth/splash_screen.dart';
import '../chat/chat_screen.dart';
import '../schedule/schedule_list_screen.dart';
import '../analytics/analytics_screen.dart';
import '../settings/settings_screen.dart';
import 'home_dashboard_screen.dart';

class HomeShell extends StatefulWidget {
  static const routeName = '/home';
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _openTab(int index) {
    setState(() => _index = index);
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<JournalProvider>().loadJournals());
    Future.microtask(() => context.read<ScheduleProvider>().load());
  }

  late final List<Widget> _pages = [
    HomeDashboardScreen(onOpenTab: _openTab),
    const ChatScreen(),
    const ScheduleListScreen(),
    AnalyticsScreen(onOpenTab: _openTab),
  ];

  String get _title {
    switch (_index) {
      case 0:
        return 'الرئيسية';
      case 1:
        return 'المساعد الذكي';
      case 2:
        return 'المواعيد';
      case 3:
        return 'الإحصائيات';
      default:
        return 'رفيقي الذكي';
    }
  }

  Future<void> _logout() async {
    Navigator.pop(context);

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل تريد تسجيل الخروج من الحساب الحالي؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('خروج'),
          ),
        ],
      ),
    );

    if (ok != true) return;

    await context.read<AuthProvider>().logout();
    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      SplashScreen.routeName,
      (route) => false,
    );
  }

  void _goTab(int i) {
    Navigator.pop(context);
    _openTab(i);
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  void _aboutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('عن رفيقي الذكي'),
        content: const Text(
          'رفيقي الذكي يساعدك على تنظيم يومك عبر اليوميات، المواعيد، المساعد الذكي، والإحصائيات.\n\nنسخة تجريبية لمشروع مادة تطبيقات الجوال.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسنًا'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    // ✅ مؤقتًا: حاول نجيب بيانات المستخدم من AuthProvider لو موجودة عندك
    // لو AuthProvider عندك فيه name/email/phone استخدمها هنا
    final auth = context.watch<AuthProvider>();
    final String userName = (auth.name.isNotEmpty) ? auth.name : 'مستخدم';
    final String userSub = auth.email.isNotEmpty
        ? auth.email
        : (auth.phone.isNotEmpty ? auth.phone : 'حساب تجريبي');

    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              // ✅ Header جميل
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [cs.primary, cs.primaryContainer],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.white.withOpacity(0.25),
                      child: const Icon(Icons.person, color: Colors.white, size: 30),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            userSub,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 10),
                          InkWell(
                            onTap: () {
  Navigator.pop(context);
  Navigator.pushNamed(context, ProfileScreen.routeName);
},

                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.manage_accounts, size: 18, color: Colors.white.withOpacity(0.95)),
                                const SizedBox(width: 6),
                                Text(
                                  'حسابي',
                                  style: TextStyle(color: Colors.white.withOpacity(0.95)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ✅ القائمة
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(10),
                  children: [
                    const SizedBox(height: 6),

                    _DrawerSectionTitle('التنقل'),
                    _DrawerItem(
                      icon: Icons.home_rounded,
                      title: 'الرئيسية',
                      selected: _index == 0,
                      onTap: () => _goTab(0),
                    ),
                    _DrawerItem(
                      icon: Icons.smart_toy_rounded,
                      title: 'المساعد الذكي',
                      selected: _index == 1,
                      onTap: () => _goTab(1),
                    ),
                    _DrawerItem(
                      icon: Icons.event_note_rounded,
                      title: 'المواعيد',
                      selected: _index == 2,
                      onTap: () => _goTab(2),
                    ),
                    _DrawerItem(
                      icon: Icons.bar_chart_rounded,
                      title: 'الإحصائيات',
                      selected: _index == 3,
                      onTap: () => _goTab(3),
                    ),

                    const SizedBox(height: 10),
                    const Divider(),

                    _DrawerSectionTitle('الحساب والتطبيق'),
                    _DrawerItem(
                      icon: Icons.settings_rounded,
                      title: 'الإعدادات',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, SettingsScreen.routeName);
                      },
                    ),
                    _DrawerItem(
                      icon: Icons.ios_share_rounded,
                      title: 'مشاركة التطبيق',
                      onTap: () {
                        Navigator.pop(context);
                        // Placeholder (بدون packages)
                        _snack('🔗 مشاركة التطبيق سيتم ربطها لاحقًا (share_plus)');
                      },
                    ),
                    _DrawerItem(
                      icon: Icons.info_outline_rounded,
                      title: 'عن التطبيق',
                      onTap: () {
                        Navigator.pop(context);
                        _aboutDialog();
                      },
                    ),
                    _DrawerItem(
                      icon: Icons.privacy_tip_outlined,
                      title: 'سياسة الخصوصية',
                      onTap: () {
                        Navigator.pop(context);
                        _snack('🔒 سيتم إضافة صفحة سياسة الخصوصية قريبًا');
                      },
                    ),

                    const SizedBox(height: 10),
                    const Divider(),

                    _DrawerItem(
                      icon: Icons.logout_rounded,
                      title: 'تسجيل الخروج',
                      danger: true,
                      onTap: _logout,
                    ),
                  ],
                ),
              ),

              // ✅ Footer صغير
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  'رفيقي الذكي • v1.0',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),

      body: IndexedStack(index: _index, children: _pages),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.smart_toy), label: 'Chat'),
          BottomNavigationBarItem(icon: Icon(Icons.event_note), label: 'المواعيد'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'إحصائيات'),
        ],
      ),
    );
  }
}

/* ------------------ Drawer Widgets ------------------ */

class _DrawerSectionTitle extends StatelessWidget {
  final String text;
  const _DrawerSectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool selected;
  final bool danger;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.selected = false,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final bg = selected ? cs.primary.withOpacity(0.10) : Colors.transparent;
    final fg = danger
        ? Colors.red
        : selected
            ? cs.primary
            : null;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: Icon(icon, color: fg),
        title: Text(title, style: TextStyle(color: fg)),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
