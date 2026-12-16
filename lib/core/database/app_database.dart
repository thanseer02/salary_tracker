import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Manages the local SQLite database with schema versioning and migrations.
class AppDatabase {
  AppDatabase({Database? testDatabase}) : _db = testDatabase;

  static const String _dbName = 'salary_planner.db';
  static const int schemaVersion = 1;

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);
    _db = await openDatabase(
      path,
      version: schemaVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    return _db!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE salary_plans (
        id INTEGER PRIMARY KEY,
        take_home_paise INTEGER NOT NULL,
        essentials_percent INTEGER NOT NULL,
        savings_percent INTEGER NOT NULL,
        flexible_percent INTEGER NOT NULL,
        use_realistic_savings INTEGER NOT NULL DEFAULT 0,
        realistic_savings_paise INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE trackers (
        id INTEGER PRIMARY KEY,
        goal_name TEXT NOT NULL,
        start_month INTEGER NOT NULL,
        start_year INTEGER NOT NULL,
        monthly_target_paise INTEGER NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tracker_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tracker_id INTEGER NOT NULL,
        month_index INTEGER NOT NULL,
        month_label TEXT NOT NULL,
        target_paise INTEGER NOT NULL,
        actual_paise INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (tracker_id) REFERENCES trackers (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE worksheets (
        month_key TEXT PRIMARY KEY,
        take_home_paise INTEGER NOT NULL,
        essentials_paise INTEGER NOT NULL,
        planned_savings_paise INTEGER NOT NULL,
        flexible_paise INTEGER NOT NULL,
        spending_habit_note TEXT NOT NULL DEFAULT '',
        check_transactions INTEGER NOT NULL DEFAULT 0,
        update_savings INTEGER NOT NULL DEFAULT 0,
        note_upcoming_bills INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE bills (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        month_key TEXT NOT NULL,
        name TEXT NOT NULL,
        amount_paise INTEGER NOT NULL,
        due_date TEXT NOT NULL,
        is_paid INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (month_key) REFERENCES worksheets (month_key) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future schema migrations go here, e.g.:
    // if (oldVersion < 2) { await db.execute('ALTER TABLE ...'); }
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
