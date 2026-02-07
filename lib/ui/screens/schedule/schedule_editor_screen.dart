import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/schedule_provider.dart';
import '../../../data/models/schedule_model.dart';

class ScheduleEditorScreen extends StatefulWidget {
  final ScheduleModel? editItem;
  const ScheduleEditorScreen({super.key, this.editItem});

  @override
  State<ScheduleEditorScreen> createState() => _ScheduleEditorScreenState();
}

class _ScheduleEditorScreenState extends State<ScheduleEditorScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String _type = 'general';
  String _repeat = 'none';
  bool _enabled = true;
  DateTime _dateTime = DateTime.now().add(const Duration(minutes: 2));

  @override
  void initState() {
    super.initState();
    final s = widget.editItem;
    if (s != null) {
      _titleCtrl.text = s.title;
      _notesCtrl.text = s.notes;
      _type = s.type;
      _repeat = s.repeat;
      _enabled = s.enabled;
      _dateTime = s.dateTime;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: _dateTime,
    );
    if (picked == null) return;

    setState(() {
      _dateTime = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _dateTime.hour,
        _dateTime.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dateTime),
    );
    if (picked == null) return;

    setState(() {
      _dateTime = DateTime(
        _dateTime.year,
        _dateTime.month,
        _dateTime.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final p = context.read<ScheduleProvider>();

    try {
      if (widget.editItem == null) {
        final err = await p.add(
          type: _type,
          title: _titleCtrl.text,
          notes: _notesCtrl.text,
          dateTime: _dateTime,
          repeat: _repeat,
          enabled: _enabled,
        );

        if (err != null) {
          _snack(err);
          return;
        }

        _snack(
          _enabled
              ? '⏰ تم حفظ الموعد وضبط المنبّه'
              : '✅ تم حفظ الموعد (المنبّه غير مفعّل)',
        );

        await Future.delayed(const Duration(milliseconds: 600));
        if (!mounted) return;
        Navigator.pop(context);
        return;
      }

      final updated = widget.editItem!.copyWith(
        type: _type,
        title: _titleCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
        dateTime: _dateTime,
        repeat: _repeat,
        enabled: _enabled,
      );

      final err = await p.update(updated);
      if (err != null) {
        _snack(err);
        return;
      }

      _snack(
        _enabled
            ? '⏰ تم تعديل الموعد وتحديث المنبّه'
            : '✅ تم تعديل الموعد (المنبّه غير مفعّل)',
      );

      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      _snack('حدث خطأ أثناء الحفظ');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editItem != null;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(isEdit ? 'تعديل موعد' : 'إضافة موعد'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  value: _type,
                  items: const [
                    DropdownMenuItem(value: 'medication', child: Text('💊 دواء')),
                    DropdownMenuItem(value: 'prayer', child: Text('🕌 صلاة')),
                    DropdownMenuItem(value: 'general', child: Text('📌 عام')),
                  ],
                  onChanged: (v) => setState(() => _type = v ?? 'general'),
                  decoration: const InputDecoration(
                    labelText: 'نوع الموعد',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'اسم الموعد',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'اسم الموعد مطلوب' : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _notesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'ملاحظات (اختياري)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(Icons.date_range),
                        label: const Text('التاريخ'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickTime,
                        icon: const Icon(Icons.access_time),
                        label: const Text('الوقت'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                Text('المحدد: $_dateTime'),

                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  value: _repeat,
                  items: const [
                    DropdownMenuItem(value: 'none', child: Text('لا يتكرر')),
                    DropdownMenuItem(value: 'daily', child: Text('يوميًا')),
                    DropdownMenuItem(value: 'weekly', child: Text('أسبوعيًا')),
                  ],
                  onChanged: (v) => setState(() => _repeat = v ?? 'none'),
                  decoration: const InputDecoration(
                    labelText: 'التكرار',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                SwitchListTile(
                  value: _enabled,
                  onChanged: (v) => setState(() => _enabled = v),
                  title: const Text('تفعيل المنبّه'),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _save,
                    child: Text(isEdit ? 'حفظ التعديل' : 'حفظ'),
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
