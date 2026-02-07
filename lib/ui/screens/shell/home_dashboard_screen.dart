import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/analytics_provider.dart';
import '../../../providers/chat_provider.dart';
import '../../../providers/journal_provider.dart';
import '../../../providers/schedule_provider.dart';

import '../journal/journal_list_screen.dart';

class HomeDashboardScreen extends StatefulWidget {
  final void Function(int index) onOpenTab;

  const HomeDashboardScreen({
    super.key,
    required this.onOpenTab,
  });

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  bool _loadedOnce = false;

  @override
void didChangeDependencies() {
  super.didChangeDependencies();

  if (!_loadedOnce) {
    _loadedOnce = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final chat = context.read<ChatProvider>();
      final journal = context.read<JournalProvider>();
      final schedule = context.read<ScheduleProvider>();
      final analytics = context.read<AnalyticsProvider>();

      analytics.load(chat: chat, journal: journal, schedule: schedule);
    });
  }
}


  @override
  Widget build(BuildContext context) {
    final analytics = context.watch<AnalyticsProvider>();
    final cs = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ✅ Header Gradient لطيف
        _HeaderCard(
          title: 'مرحبًا 👋',
          subtitle: 'اختر خدمة بسرعة لتسهيل يومك',
          primary: cs.primary,
          secondary: cs.secondary,
          onOpenChat: () => widget.onOpenTab(1),
        ),

        const SizedBox(height: 14),

        // ✅ ملخص الأسبوع بشكل أنيق
        _WeeklySummaryCard(
          chatCount: analytics.weekTotalMessages,
          journalsCount: analytics.weekJournals,
          onOpenAnalytics: () => widget.onOpenTab(3),
        ),

        const SizedBox(height: 16),

        // ✅ خدمات سريعة بألوان ممتعة
        GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _QuickCard(
              icon: Icons.smart_toy,
              title: 'المساعد الذكي',
              subtitle: 'تحدث وحلل مزاجك',
              tint: cs.primary,
              onTap: () => widget.onOpenTab(1),
            ),
            _QuickCard(
              icon: Icons.book_rounded,
              title: 'اليوميات',
              subtitle: 'اكتب أفكارك',
              tint: cs.secondary,
              onTap: () => Navigator.pushNamed(
                context,
                JournalListScreen.routeName,
              ),
            ),
            _QuickCard(
              icon: Icons.event_note_rounded,
              title: 'المواعيد',
              subtitle: 'نظم يومك',
              tint: const Color(0xFFF59E0B), // Accent
              onTap: () => widget.onOpenTab(2),
            ),
            _QuickCard(
              icon: Icons.bar_chart_rounded,
              title: 'الإحصائيات',
              subtitle: 'شاهد تقدمك',
              tint: const Color(0xFFEC4899), // Pink Accent
              onTap: () => widget.onOpenTab(3),
            ),
          ],
        ),

        const SizedBox(height: 18),

        // ✅ بطاقة لطيفة صغيرة (تشجيع/ملاحظة)
        _TipCard(
          icon: Icons.auto_awesome,
          title: 'اقتراح اليوم',
          body: 'جرّب كتابة سطرين في اليوميات، يساعدك تلاحظ تحسّنك خلال الأسبوع.',
        ),
      ],
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color primary;
  final Color secondary;
  final VoidCallback onOpenChat;

  const _HeaderCard({
    required this.title,
    required this.subtitle,
    required this.primary,
    required this.secondary,
    required this.onOpenChat,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primary.withOpacity(0.95),
            secondary.withOpacity(0.85),
          ],
        ),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white,
            child: Icon(Icons.smart_toy, color: Colors.black87),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.95),
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: onOpenChat,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.18),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('ابدأ'),
          ),
        ],
      ),
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  final int chatCount;
  final int journalsCount;
  final VoidCallback onOpenAnalytics;

  const _WeeklySummaryCard({
    required this.chatCount,
    required this.journalsCount,
    required this.onOpenAnalytics,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ملخص آخر 7 أيام',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    icon: Icons.chat_bubble_outline,
                    label: 'رسائل الشات',
                    value: chatCount,
                    tint: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MiniStat(
                    icon: Icons.book_outlined,
                    label: 'اليوميات',
                    value: journalsCount,
                    tint: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onOpenAnalytics,
                icon: const Icon(Icons.bar_chart),
                label: const Text('عرض التفاصيل'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final Color tint;

  const _MiniStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) {
    final bg = tint.withOpacity(0.10);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tint.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: tint.withOpacity(0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: tint),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                const SizedBox(height: 2),
                Text(
                  value.toString(),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color tint;
  final VoidCallback onTap;

  const _QuickCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: tint.withOpacity(0.10),
          border: Border.all(color: tint.withOpacity(0.22)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: tint.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: tint, size: 26),
              ),
              const Spacer(),
              Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _TipCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(body),
      ),
    );
  }
}
