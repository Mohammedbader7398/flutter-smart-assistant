import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:flutter_application_1/providers/journal_provider.dart';
import 'package:flutter_application_1/data/models/journal_model.dart';

import 'package:flutter_application_1/ui/widgets/emotion_picker.dart';
import 'package:flutter_application_1/services/emotion/emotion_service.dart';

class JournalEditorScreen extends StatefulWidget {
  final JournalModel? editJournal;
  const JournalEditorScreen({super.key, this.editJournal});

  @override
  State<JournalEditorScreen> createState() => _JournalEditorScreenState();
}

class _JournalEditorScreenState extends State<JournalEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contentCtrl = TextEditingController();

  String _mood = 'neutral';
  String _sentiment = 'neutral';

  // ✅ جديد
  EmotionResult? _face;
  bool _autoMoodFromFace = true; // مزاج تلقائي من الصورة
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final j = widget.editJournal;
    if (j != null) {
      _contentCtrl.text = j.content;
      _mood = j.mood;
      _sentiment = j.sentiment;

      // لو كانت محفوظة سابقًا
      if ((j.faceEmotion ?? '').trim().isNotEmpty) {
        _face = EmotionResult(
          label: j.faceEmotion!.trim(),
          confidence: j.faceConfidence ?? 0.0,
          top3: [
            MapEntry(j.faceEmotion!.trim(), j.faceConfidence ?? 0.0),
          ],
        );
      }
    }
  }

  @override
  void dispose() {
    _contentCtrl.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  /// ✅ تحويل Emotion إلى Mood (3 حالات فقط)
  String _emotionToMood(String emotion) {
    final e = emotion.toLowerCase();

    if (e.contains('happy') || e.contains('joy') || e.contains('surprise')) {
      return 'happy';
    }
    if (e.contains('neutral')) {
      return 'neutral';
    }
    if (e.contains('sad') ||
        e.contains('fear') ||
        e.contains('angry') ||
        e.contains('anger') ||
        e.contains('disgust')) {
      return 'sad';
    }

    // افتراضي
    return 'neutral';
  }

  Future<void> _analyze({required bool fromCamera}) async {
    if (_saving) return;

    final res = await EmotionPicker.pickAndAnalyze(
      context,
      preferCamera: fromCamera,
    );

    if (!mounted) return;

    if (res == null) {
      _snack('تم الإلغاء');
      return;
    }

    setState(() {
      _face = res;
      if (_autoMoodFromFace) {
        _mood = _emotionToMood(res.label);
      }
    });

    _snack('✅ تم تحليل الوجه');
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final provider = context.read<JournalProvider>();

    final faceEmotion = _face?.label;
    final faceConfidence = _face?.confidence;

    if (widget.editJournal == null) {
      final err = await provider.addJournal(
        content: _contentCtrl.text,
        mood: _mood,
        sentiment: _sentiment,
        faceEmotion: faceEmotion,
        faceConfidence: faceConfidence,
      );

      if (err != null) {
        setState(() => _saving = false);
        _snack(err);
        return;
      }
    } else {
      final updated = widget.editJournal!.copyWith(
        content: _contentCtrl.text,
        mood: _mood,
        sentiment: _sentiment,
        faceEmotion: faceEmotion,
        faceConfidence: faceConfidence,
      );

      final err = await provider.updateJournal(updated);
      if (err != null) {
        setState(() => _saving = false);
        _snack(err);
        return;
      }
    }

    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editJournal != null;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(isEdit ? 'تعديل مذكرة' : 'إضافة مذكرة'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving ? const Text('...') : const Text('حفظ'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'كيف كان شعورك اليوم؟',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                Wrap(
                  spacing: 10,
                  children: [
                    _MoodChip(
                      selected: _mood == 'happy',
                      emoji: '😊',
                      label: 'جيد',
                      color: const Color(0xFF10B981),
                      onTap: () => setState(() => _mood = 'happy'),
                    ),
                    _MoodChip(
                      selected: _mood == 'neutral',
                      emoji: '😐',
                      label: 'عادي',
                      color: cs.primary,
                      onTap: () => setState(() => _mood = 'neutral'),
                    ),
                    _MoodChip(
                      selected: _mood == 'sad',
                      emoji: '😔',
                      label: 'متعب',
                      color: const Color(0xFFEF4444),
                      onTap: () => setState(() => _mood = 'sad'),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ✅ تحليل الوجه بأزرار واضحة
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'تحليل الوجه (اختياري)',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),

                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('تعديل المزاج تلقائيًا من الصورة'),
                          subtitle: const Text('يمكنك تغييره يدويًا بعد ذلك'),
                          value: _autoMoodFromFace,
                          onChanged: (v) => setState(() => _autoMoodFromFace = v),
                        ),

                        const SizedBox(height: 10),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _saving ? null : () => _analyze(fromCamera: true),
                                icon: const Icon(Icons.camera_alt_outlined),
                                label: const Text('كاميرا'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _saving ? null : () => _analyze(fromCamera: false),
                                icon: const Icon(Icons.photo_library_outlined),
                                label: const Text('المعرض'),
                              ),
                            ),
                          ],
                        ),

                        if (_face != null) ...[
                          const SizedBox(height: 12),
                          _FaceResultCard(r: _face!),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _contentCtrl,
                  maxLines: 10,
                  decoration: const InputDecoration(
                    labelText: 'اكتب ما تشعر به...',
                    alignLabelWithHint: true,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'اكتب شيئًا أولًا';
                    if (v.trim().length < 3) return 'المحتوى قصير جدًا';
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.check),
                    label: Text(isEdit ? 'حفظ التعديل' : 'حفظ'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FaceResultCard extends StatelessWidget {
  final EmotionResult r;
  const _FaceResultCard({required this.r});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.primary.withOpacity(0.25)),
        color: cs.primary.withOpacity(0.06),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('النتيجة', style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.face),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${r.label}  ${(r.confidence * 100).toStringAsFixed(1)}%',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: r.top3.map((e) {
              return Chip(
                label: Text('${e.key} ${(e.value * 100).toStringAsFixed(0)}%'),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _MoodChip extends StatelessWidget {
  final bool selected;
  final String emoji;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MoodChip({
    required this.selected,
    required this.emoji,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onTap(),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
      selectedColor: color.withOpacity(0.2),
      backgroundColor: Colors.grey.shade200,
      labelStyle: TextStyle(
        color: selected ? color : Colors.black87,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: selected ? color : Colors.transparent),
      ),
    );
  }
}