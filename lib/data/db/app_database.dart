import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'rafiqy_smart.db');

    return openDatabase(
      path,
      version: 3, // ✅ رفعنا النسخة
      onCreate: (db, version) async {
        // ✅ journals مع الأعمدة الجديدة
        await db.execute('''
          CREATE TABLE journals (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            content TEXT NOT NULL,
            mood TEXT NOT NULL,
            sentiment TEXT NOT NULL,
            created_at TEXT NOT NULL,
            face_emotion TEXT,
            face_confidence REAL
          )
        ''');

        await db.execute('''
          CREATE TABLE schedules (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            type TEXT NOT NULL,
            title TEXT NOT NULL,
            notes TEXT NOT NULL,
            date_time TEXT NOT NULL,
            repeat TEXT NOT NULL,
            enabled INTEGER NOT NULL
          )
        ''');
      },

      onUpgrade: (db, oldVersion, newVersion) async {
        // ✅ من v1 إلى v2: إنشاء schedules
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS schedules (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              type TEXT NOT NULL,
              title TEXT NOT NULL,
              notes TEXT NOT NULL,
              date_time TEXT NOT NULL,
              repeat TEXT NOT NULL,
              enabled INTEGER NOT NULL
            )
          ''');
        }

        // ✅ من v2 إلى v3: إضافة أعمدة تحليل الوجه لجدول journals
        if (oldVersion < 3) {
          // نضيف الأعمدة بدون ما نمسح البيانات
          await _addColumnIfNotExists(db, 'journals', 'face_emotion', 'TEXT');
          await _addColumnIfNotExists(db, 'journals', 'face_confidence', 'REAL');
        }
      },
    );
  }

  /// ✅ آمن: يضيف العمود إذا لم يكن موجودًا
  Future<void> _addColumnIfNotExists(
    Database db,
    String table,
    String column,
    String type,
  ) async {
    final cols = await db.rawQuery("PRAGMA table_info($table)");
    final exists = cols.any((c) => c['name'] == column);
    if (!exists) {
      await db.execute("ALTER TABLE $table ADD COLUMN $column $type");
    }
  }
}
