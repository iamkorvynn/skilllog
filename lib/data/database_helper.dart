import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Manages the local SQLite database schema and connection lifecycle.
class DatabaseHelper {
  DatabaseHelper({
    DatabaseFactory? factory,
    String? dbPathOverride,
  }) : this._factory = factory,
       this._dbPathOverride = dbPathOverride;

  static const String databaseName = 'skilllog.db';
  static const int databaseVersion = 1;

  static const String tableSkills = 'skills';
  static const String tableSessions = 'practice_sessions';
  static const String tableSettings = 'app_settings';

  final DatabaseFactory? _factory;
  final String? _dbPathOverride;
  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) {
      return existing;
    }
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final factory = _factory ?? databaseFactory;
    final path = _dbPathOverride ??
        p.join(await factory.getDatabasesPath(), databaseName);

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: databaseVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _onCreate,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableSkills (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        icon_key TEXT NOT NULL,
        daily_target_minutes INTEGER NOT NULL DEFAULT 0,
        weekly_target_minutes INTEGER NOT NULL DEFAULT 0,
        notes TEXT NOT NULL DEFAULT '',
        is_focus INTEGER NOT NULL DEFAULT 0,
        reminder_enabled INTEGER NOT NULL DEFAULT 0,
        reminder_hour INTEGER,
        reminder_minute INTEGER,
        created_at_ms INTEGER NOT NULL,
        updated_at_ms INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableSessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        skill_id INTEGER NOT NULL,
        practiced_at_ms INTEGER NOT NULL,
        duration_minutes INTEGER NOT NULL,
        notes TEXT NOT NULL DEFAULT '',
        rating INTEGER NOT NULL,
        source TEXT NOT NULL DEFAULT 'manual',
        created_at_ms INTEGER NOT NULL,
        FOREIGN KEY (skill_id) REFERENCES $tableSkills (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_sessions_skill_id
      ON $tableSessions (skill_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_sessions_practiced_at
      ON $tableSessions (practiced_at_ms DESC)
    ''');

    await db.execute('''
      CREATE TABLE $tableSettings (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        global_reminder_enabled INTEGER NOT NULL DEFAULT 0,
        global_reminder_hour INTEGER NOT NULL DEFAULT 20,
        global_reminder_minute INTEGER NOT NULL DEFAULT 0,
        week_start_day INTEGER NOT NULL DEFAULT 1,
        theme_mode TEXT NOT NULL DEFAULT 'dark'
      )
    ''');
  }

  Future<void> close() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
    }
    _database = null;
  }
}
