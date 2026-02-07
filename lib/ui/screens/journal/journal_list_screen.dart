import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/journal_provider.dart';
import '../../../data/models/journal_model.dart';
import 'journal_editor_screen.dart';


class JournalListScreen extends StatefulWidget {
  static const routeName = '/journals';
  const JournalListScreen({super.key});

  @override
  State<JournalListScreen> createState() => _JournalListScreenState();
}

class _JournalListScreenState extends State<JournalListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<JournalProvider>().loadJournals());
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<JournalProvider>();

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('اليوميات'),
        actions: [
          IconButton(
            tooltip: 'تحديث',
            onPressed: () => context.read<JournalProvider>().loadJournals(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const JournalEditorScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('إضافة'),
      ),
      body: p.loading
          ? const Center(child: CircularProgressIndicator())
          : p.journals.isEmpty
              ? const _EmptyJournal()
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: p.journals.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _JournalCard(journal: p.journals[i]),
                ),
    );
  }
}

class _EmptyJournal extends StatelessWidget {
  const _EmptyJournal();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: cs.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Icon(Icons.book_rounded, size: 42, color: cs.primary),
            ),
            const SizedBox(height: 14),
            const Text(
              'لا توجد يوميات بعد ✍️',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'ابدأ بكتابة أول مذكرة اليوم.\nسيساعدك ذلك على فهم يومك بشكل أفضل.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700, height: 1.3),
            ),
          ],
        ),
      ),
    );
  }
}

class _JournalCard extends StatelessWidget {
  final JournalModel journal;
  const _JournalCard({required this.journal});

  @override
  Widget build(BuildContext context) {
    final p = context.read<JournalProvider>();
    final cs = Theme.of(context).colorScheme;

    final mood = _MoodUI.from(journal.mood, cs);
    final dateLabel = _DateLabel.format(journal.createdAt);

    final hasFace = (journal.faceEmotion != null && journal.faceEmotion!.trim().isNotEmpty);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => JournalEditorScreen(editJournal: journal)),
      ),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: mood.bg,
          border: Border.all(color: mood.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // top row
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: mood.iconBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Text(mood.emoji, style: const TextStyle(fontSize: 20)),
                  ),
                  const SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dateLabel,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          mood.label,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: mood.text,
                          ),
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                    tooltip: 'حذف',
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('حذف المذكرة'),
                          content: const Text('هل تريد حذف هذه المذكرة؟'),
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

                      if (ok == true && journal.id != null) {
                        await p.deleteJournal(journal.id!);
                      }
                    },
                    icon: Icon(Icons.delete_outline, color: Colors.red.shade400),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Text(
                journal.content,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, height: 1.35),
              ),

              const SizedBox(height: 10),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Chip(text: 'مزاج: ${mood.short}', color: mood.chip),
                  _Chip(text: 'تحليل: ${journal.sentiment}', color: cs.primary.withOpacity(0.14)),

                  // ✅ جديد: تحليل الوجه
                  if (hasFace)
                    _Chip(
                      text: _faceChipText(journal),
                      color: cs.secondary.withOpacity(0.14),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _faceChipText(JournalModel j) {
    final emo = j.faceEmotion!.trim();
    final emoji = _faceEmoji(emo);

    final conf = j.faceConfidence;
    if (conf == null || conf <= 0) {
      return 'وجه: $emoji $emo';
    }
    return 'وجه: $emoji $emo ${(conf * 100).toStringAsFixed(0)}%';
  }

  String _faceEmoji(String emo) {
    final e = emo.toLowerCase();
    if (e.contains('happy') || e.contains('joy')) return '😄';
    if (e.contains('sad')) return '😔';
    if (e.contains('angry') || e.contains('anger')) return '😠';
    if (e.contains('surprise')) return '😮';
    if (e.contains('fear')) return '😨';
    if (e.contains('disgust')) return '🤢';
    return '🙂';
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final Color color;
  const _Chip({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12)),
    );
  }
}

class _MoodUI {
  final String emoji;
  final String label;
  final String short;
  final Color bg;
  final Color border;
  final Color iconBg;
  final Color text;
  final Color chip;

  _MoodUI({
    required this.emoji,
    required this.label,
    required this.short,
    required this.bg,
    required this.border,
    required this.iconBg,
    required this.text,
    required this.chip,
  });

  static _MoodUI from(String mood, ColorScheme cs) {
    switch (mood) {
      case 'happy':
        return _MoodUI(
          emoji: '😊',
          label: 'مزاج جيد',
          short: 'جيد',
          bg: const Color(0xFFECFDF5),
          border: const Color(0xFFBBF7D0),
          iconBg: const Color(0xFFD1FAE5),
          text: const Color(0xFF065F46),
          chip: const Color(0xFFDCFCE7),
        );
      case 'sad':
        return _MoodUI(
          emoji: '😔',
          label: 'مزاج متعب',
          short: 'متعب',
          bg: const Color(0xFFFFF1F2),
          border: const Color(0xFFFECACA),
          iconBg: const Color(0xFFFEE2E2),
          text: const Color(0xFF991B1B),
          chip: const Color(0xFFFFE4E6),
        );
      default:
        return _MoodUI(
          emoji: '😐',
          label: 'مزاج عادي',
          short: 'عادي',
          bg: cs.primary.withOpacity(0.06),
          border: cs.primary.withOpacity(0.18),
          iconBg: cs.primary.withOpacity(0.14),
          text: cs.primary,
          chip: cs.primary.withOpacity(0.14),
        );
    }
  }
}

class _DateLabel {
  static String format(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(d.year, d.month, d.day);

    final diff = today.difference(date).inDays;
    if (diff == 0) return 'اليوم';
    if (diff == 1) return 'أمس';
    return '${d.year}/${_two(d.month)}/${_two(d.day)}';
  }

  static String _two(int v) => v.toString().padLeft(2, '0');
}
