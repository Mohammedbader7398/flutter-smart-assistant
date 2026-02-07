import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../providers/analytics_provider.dart';
import '../../../providers/chat_provider.dart';
import '../../../providers/journal_provider.dart';
import '../../../providers/schedule_provider.dart';

class AnalyticsScreen extends StatefulWidget {
  static const routeName = '/analytics';
  final void Function(int index)? onOpenTab;

  const AnalyticsScreen({super.key, this.onOpenTab});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  ChatProvider? _chat;
  JournalProvider? _journal;
  ScheduleProvider? _schedule;

  bool _scheduled = false;

  void _scheduleLoad() {
    if (_scheduled) return;
    _scheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted) return;

      final analytics = context.read<AnalyticsProvider>();
      final chat = context.read<ChatProvider>();
      final journal = context.read<JournalProvider>();
      final schedule = context.read<ScheduleProvider>();

      analytics.load(chat: chat, journal: journal, schedule: schedule);
    });
  }

  void _onDepsChanged() {
    _scheduleLoad();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final chat = context.read<ChatProvider>();
    final journal = context.read<JournalProvider>();
    final schedule = context.read<ScheduleProvider>();

    // أول مرة: اربط listeners
    if (_chat == null && _journal == null && _schedule == null) {
      _chat = chat;
      _journal = journal;
      _schedule = schedule;

      _chat!.addListener(_onDepsChanged);
      _journal!.addListener(_onDepsChanged);
      _schedule!.addListener(_onDepsChanged);

      // تحميل أولي
      _scheduleLoad();
      return;
    }

    // لو تغيرت مراجع providers (نادرًا) نفك ونركّب
    if (_chat != chat || _journal != journal || _schedule != schedule) {
      _chat?.removeListener(_onDepsChanged);
      _journal?.removeListener(_onDepsChanged);
      _schedule?.removeListener(_onDepsChanged);

      _chat = chat;
      _journal = journal;
      _schedule = schedule;

      _chat!.addListener(_onDepsChanged);
      _journal!.addListener(_onDepsChanged);
      _schedule!.addListener(_onDepsChanged);

      _scheduleLoad();
    }
  }

  @override
  void dispose() {
    _chat?.removeListener(_onDepsChanged);
    _journal?.removeListener(_onDepsChanged);
    _schedule?.removeListener(_onDepsChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.watch<AnalyticsProvider>();
    final cs = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: cs.surfaceContainerLowest,
        appBar: AppBar(
          title: const Text('الإحصائيات'),
          centerTitle: true,
          elevation: 0,
          backgroundColor: cs.surface,
          surfaceTintColor: cs.surface,
          bottom: TabBar(
            indicatorSize: TabBarIndicatorSize.tab,
            indicator: BoxDecoration(
              color: cs.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            labelColor: cs.primary,
            unselectedLabelColor: cs.onSurfaceVariant,
            tabs: const [
              Tab(text: 'أسبوعي'),
              Tab(text: 'شهري'),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              _WeeklyTab(a: a),
              _MonthlyTab(a: a),
            ],
          ),
        ),
      ),
    );
  }
}


class _WeeklyTab extends StatelessWidget {
  final AnalyticsProvider a;
  const _WeeklyTab({required this.a});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _StatCard(
          title: 'ملخص آخر 7 أيام',
          rows: {
            'رسائل الشات': a.weekTotalMessages,
            'اليوميات': a.weekJournals,
            'المواعيد': a.weekSchedules,
            'المواعيد القادمة': a.upcomingSchedules,
          },
        ),
        const SizedBox(height: 16),
        _MapBarChartCard(title: 'الشات (أسبوعي)', data: a.weekChatByDay),
        const SizedBox(height: 16),
        _MapBarChartCard(title: 'اليوميات (أسبوعي)', data: a.weekJournalsByDay),
        const SizedBox(height: 16),
        _MapBarChartCard(title: 'المواعيد (أسبوعي)', data: a.weekSchedulesByDay),
      ],
    );
  }
}

class _MonthlyTab extends StatelessWidget {
  final AnalyticsProvider a;
  const _MonthlyTab({required this.a});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _StatCard(
          title: 'ملخص آخر 30 يوم',
          rows: {
            'رسائل الشات': a.monthTotalMessages,
            'اليوميات': a.monthJournals,
            'المواعيد': a.monthSchedules,
            'المواعيد القادمة': a.upcomingSchedules,
            'إجمالي المواعيد': a.scheduleCount,
          },
        ),
        const SizedBox(height: 16),
        _ListBarChartCard(
          title: 'الشات (شهري مجمّع)',
          values: a.monthChatBuckets,
          labels: const ['1', '2', '3', '4', '5'],
          footer: 'تجميع آخر 30 يوم إلى 5 فترات لتسهيل القراءة',
        ),
        const SizedBox(height: 16),
        _ListBarChartCard(
          title: 'اليوميات (شهري مجمّع)',
          values: a.monthJournalBuckets,
          labels: const ['1', '2', '3', '4', '5'],
        ),
        const SizedBox(height: 16),
        _ListBarChartCard(
          title: 'المواعيد (شهري مجمّع)',
          values: a.monthScheduleBuckets,
          labels: const ['1', '2', '3', '4', '5'],
        ),
      ],
    );
  }
}


class _StatCard extends StatelessWidget {
  final String title;
  final Map<String, int> rows;

  const _StatCard({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: cs.surface,
      surfaceTintColor: cs.surfaceTint,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Divider(color: cs.outlineVariant),
            ...rows.entries.map(
              (e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(e.key, style: TextStyle(color: cs.onSurfaceVariant)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: cs.outlineVariant),
                      ),
                      child: Text(
                        e.value.toString(),
                        style: TextStyle(fontWeight: FontWeight.bold, color: cs.onSurface),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapBarChartCard extends StatelessWidget {
  final String title;
  final Map<String, int> data;

  const _MapBarChartCard({required this.title, required this.data});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final entries = data.entries.toList();

    final maxY =
        (entries.map((e) => e.value).fold<int>(0, (a, b) => a > b ? a : b) + 1).toDouble();

    final groups = <BarChartGroupData>[];
    for (int i = 0; i < entries.length; i++) {
      groups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: entries[i].value.toDouble(),
              width: 14,
              borderRadius: BorderRadius.circular(8),
              color: cs.primary,
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: maxY,
                color: cs.primary.withOpacity(0.10),
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      elevation: 0,
      color: cs.surface,
      surfaceTintColor: cs.surfaceTint,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 250,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Expanded(
                child: entries.isEmpty
                    ? Center(
                        child: Text('لا توجد بيانات كافية للعرض الآن',
                            style: TextStyle(color: cs.onSurfaceVariant)),
                      )
                    : BarChart(
                        BarChartData(
                          maxY: maxY,
                          barGroups: groups,
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            getDrawingHorizontalLine: (value) =>
                                FlLine(color: cs.outlineVariant, strokeWidth: 1),
                          ),
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: true, reservedSize: 32),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final i = value.toInt();
                                  if (i < 0 || i >= entries.length) return const SizedBox.shrink();
                                  final day = entries[i].key.substring(8, 10);
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(day, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListBarChartCard extends StatelessWidget {
  final String title;
  final List<int> values;
  final List<String> labels;
  final String? footer;

  const _ListBarChartCard({
    required this.title,
    required this.values,
    required this.labels,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final maxY = (values.fold<int>(0, (a, b) => a > b ? a : b) + 1).toDouble();

    final groups = <BarChartGroupData>[];
    for (int i = 0; i < values.length; i++) {
      groups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: values[i].toDouble(),
              width: 18,
              borderRadius: BorderRadius.circular(8),
              color: cs.primary,
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: maxY,
                color: cs.primary.withOpacity(0.10),
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      elevation: 0,
      color: cs.surface,
      surfaceTintColor: cs.surfaceTint,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: footer == null ? 260 : 290,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Expanded(
                child: values.isEmpty
                    ? Center(
                        child: Text('لا توجد بيانات كافية للعرض الآن',
                            style: TextStyle(color: cs.onSurfaceVariant)),
                      )
                    : BarChart(
                        BarChartData(
                          maxY: maxY,
                          barGroups: groups,
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            getDrawingHorizontalLine: (value) =>
                                FlLine(color: cs.outlineVariant, strokeWidth: 1),
                          ),
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: true, reservedSize: 32),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final i = value.toInt();
                                  if (i < 0 || i >= labels.length) return const SizedBox.shrink();
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(labels[i],
                                        style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
              if (footer != null) ...[
                const SizedBox(height: 10),
                Text(footer!, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
