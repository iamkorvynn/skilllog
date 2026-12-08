import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/data/database_helper.dart';
import '../helpers/test_db_helper.dart';

void main() {
  group('DatabaseHelper', () {
    late DatabaseHelper helper;

    setUp(() async {
      helper = await createTestDatabaseHelper();
    });

    tearDown(() async {
      await helper.close();
    });

    test('starts completely empty with zero skills and zero sessions', () async {
      final db = await helper.database;
      final skills = await db.query(DatabaseHelper.tableSkills);
      final sessions = await db.query(DatabaseHelper.tableSessions);
      final settings = await db.query(DatabaseHelper.tableSettings);

      expect(skills, isEmpty);
      expect(sessions, isEmpty);
      expect(settings, isEmpty);
    });

    test('enforces foreign keys and cascades session deletion on skill delete', () async {
      final db = await helper.database;
      final fkResult = await db.rawQuery('PRAGMA foreign_keys');
      expect(fkResult.first.values.first, 1);

      final skillId = await db.insert(DatabaseHelper.tableSkills, {
        'name': 'Guitar',
        'category': 'Music',
        'color_value': 0xFFF59E0B,
        'icon_key': 'music_note',
        'daily_target_minutes': 30,
        'weekly_target_minutes': 150,
        'notes': '',
        'is_focus': 0,
        'reminder_enabled': 0,
        'created_at_ms': 1700000000000,
        'updated_at_ms': 1700000000000,
      });

      await db.insert(DatabaseHelper.tableSessions, {
        'skill_id': skillId,
        'practiced_at_ms': 1700000100000,
        'duration_minutes': 25,
        'notes': 'Warmup',
        'rating': 4,
        'source': 'manual',
        'created_at_ms': 1700000100000,
      });

      expect((await db.query(DatabaseHelper.tableSessions)).length, 1);
      await db.delete(
        DatabaseHelper.tableSkills,
        where: 'id = ?',
        whereArgs: [skillId],
      );
      expect(await db.query(DatabaseHelper.tableSessions), isEmpty);
    });

    test('creates expected indexes and enforces settings singleton row check', () async {
      final db = await helper.database;
      final indexes = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'index' AND tbl_name = ?",
        [DatabaseHelper.tableSessions],
      );
      final names = indexes.map((r) => r['name']).toSet();
      expect(names, contains('idx_sessions_skill_id'));
      expect(names, contains('idx_sessions_practiced_at'));

      await expectLater(
        () => db.insert(DatabaseHelper.tableSettings, {
          'id': 2,
          'global_reminder_enabled': 0,
          'global_reminder_hour': 20,
          'global_reminder_minute': 0,
          'week_start_day': 1,
          'theme_mode': 'dark',
        }),
        throwsException,
      );
    });

    test('reopening database helper creates fresh usable connection after close', () async {
      final db1 = await helper.database;
      expect(db1.isOpen, isTrue);
      await helper.close();
      final db2 = await helper.database;
      expect(db2.isOpen, isTrue);
    });
  });
}
