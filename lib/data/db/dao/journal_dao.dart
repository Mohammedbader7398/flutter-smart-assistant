import '../app_database.dart';
import '../../models/journal_model.dart';

class JournalDao {
  Future<int> insert(JournalModel journal) async {
    final db = await AppDatabase.instance.database;
    return db.insert('journals', journal.toMap());
  }

  Future<List<JournalModel>> getAll() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'journals',
      orderBy: 'created_at DESC',
    );
    return rows.map(JournalModel.fromMap).toList();
  }

  Future<int> update(JournalModel journal) async {
    final db = await AppDatabase.instance.database;
    return db.update(
      'journals',
      journal.toMap(),
      where: 'id = ?',
      whereArgs: [journal.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await AppDatabase.instance.database;
    return db.delete(
      'journals',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
