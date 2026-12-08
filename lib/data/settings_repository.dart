import '../models/app_settings.dart';
import 'database_helper.dart';

/// SQLite repository for [AppSettings] and full data wipe.
class SettingsRepository {
  SettingsRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<AppSettings> loadSettings() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseHelper.tableSettings,
      where: 'id = 1',
      limit: 1,
    );
    if (rows.isEmpty) {
      return const AppSettings();
    }
    return AppSettings.fromMap(rows.first);
  }

  Future<AppSettings> saveSettings(AppSettings settings) async {
    final db = await _dbHelper.database;
    await db.rawInsert(
      '''
      INSERT INTO ${DatabaseHelper.tableSettings} (
        id,
        global_reminder_enabled,
        global_reminder_hour,
        global_reminder_minute,
        week_start_day,
        theme_mode
      ) VALUES (1, ?, ?, ?, ?, ?)
      ON CONFLICT(id) DO UPDATE SET
        global_reminder_enabled = excluded.global_reminder_enabled,
        global_reminder_hour = excluded.global_reminder_hour,
        global_reminder_minute = excluded.global_reminder_minute,
        week_start_day = excluded.week_start_day,
        theme_mode = excluded.theme_mode
      ''',
      <Object?>[
        settings.globalReminderEnabled ? 1 : 0,
        settings.globalReminderHour,
        settings.globalReminderMinute,
        settings.weekStartDay,
        settings.themeMode.name,
      ],
    );
    return settings;
  }

  /// Deletes all skills, sessions, and resets settings back to empty defaults.
  Future<void> clearAllData() async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete(DatabaseHelper.tableSessions);
      await txn.delete(DatabaseHelper.tableSkills);
      await txn.delete(DatabaseHelper.tableSettings);
    });
  }
}
