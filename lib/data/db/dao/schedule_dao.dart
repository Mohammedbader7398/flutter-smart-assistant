import '../app_database.dart';
import '../../models/schedule_model.dart';

class ScheduleDao {
  Future<int> insert(ScheduleModel s) async {
    final db = await AppDatabase.instance.database;
    return db.insert('schedules', s.toMap());
  }

  Future<List<ScheduleModel>> getAll() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('schedules', orderBy: 'date_time ASC');
    return rows.map((e) => ScheduleModel.fromMap(e)).toList();
  }

  Future<int> update(ScheduleModel s) async {
    final db = await AppDatabase.instance.database;
    return db.update(
      'schedules',
      s.toMap(),
      where: 'id = ?',
      whereArgs: [s.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await AppDatabase.instance.database;
    return db.delete('schedules', where: 'id = ?', whereArgs: [id]);
  }
}
