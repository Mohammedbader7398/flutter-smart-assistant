import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/db/dao/journal_dao.dart';
import 'package:flutter_application_1/data/models/journal_model.dart';

class JournalProvider extends ChangeNotifier {
  final JournalDao _dao = JournalDao();

  List<JournalModel> _journals = [];
  bool _loading = false;

  List<JournalModel> get journals => _journals;
  bool get loading => _loading;

  Future<void> loadJournals() async {
    _setLoading(true);
    _journals = await _dao.getAll();
    _setLoading(false);
  }

  /// ✅ ADD with Face Analysis support
  Future<String?> addJournal({
    required String content,
    required String mood,
    required String sentiment,

    // ✅ جديد
    String? faceEmotion,
    double? faceConfidence,
  }) async {
    if (content.trim().isEmpty) return 'المحتوى لا يمكن أن يكون فارغًا';

    final journal = JournalModel(
      content: content.trim(),
      mood: mood,
      sentiment: sentiment,
      createdAt: DateTime.now(),

      // ✅ جديد
      faceEmotion: faceEmotion,
      faceConfidence: faceConfidence,
    );

    await _dao.insert(journal);
    await loadJournals();
    return null;
  }

  /// ✅ UPDATE supports face fields automatically via JournalModel
  Future<String?> updateJournal(JournalModel journal) async {
    if (journal.id == null) return 'لا يمكن تعديل مذكرة بدون ID';
    if (journal.content.trim().isEmpty) return 'المحتوى لا يمكن أن يكون فارغًا';

    await _dao.update(journal);
    await loadJournals();
    return null;
  }

  Future<void> deleteJournal(int id) async {
    await _dao.delete(id);
    await loadJournals();
  }

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }
}
