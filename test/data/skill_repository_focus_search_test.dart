import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/data/skill_repository.dart';
import 'package:skilllog/models/skill.dart';
import '../helpers/test_db_helper.dart';

Skill _draft(String name, {bool isFocus = false}) => Skill(
  name: name,
  category: 'Coding',
  colorValue: 0xFF14B8A6,
  iconKey: 'code',
  dailyTargetMinutes: 30,
  weeklyTargetMinutes: 150,
  isFocus: isFocus,
  createdAtMs: 1700000000000,
  updatedAtMs: 1700000000000,
);

void main() {
  group('SkillRepository search & focus', () {
    late DatabaseHelper dbHelper;
    late SkillRepository repo;

    setUp(() async {
      dbHelper = await createTestDatabaseHelper();
      repo = SkillRepository(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('searchSkillsByName filters case-insensitively', () async {
      await repo.createSkill(_draft('Acoustic Guitar'));
      await repo.createSkill(_draft('Rust Systems'));
      await repo.createSkill(_draft('Electric Guitar'));

      final guitars = await repo.searchSkillsByName('guitar');
      expect(guitars.map((s) => s.name).toList(), [
        'Acoustic Guitar',
        'Electric Guitar',
      ]);

      final all = await repo.searchSkillsByName('  ');
      expect(all.length, 3);
    });

    test('setFocusSkill ensures only one skill is focus at a time', () async {
      final first = await repo.createSkill(_draft('Guitar', isFocus: true));
      final second = await repo.createSkill(_draft('Spanish'));

      await repo.setFocusSkill(second.id!);
      final updatedFirst = await repo.getSkillById(first.id!);
      final updatedSecond = await repo.getSkillById(second.id!);

      expect(updatedFirst?.isFocus, isFalse);
      expect(updatedSecond?.isFocus, isTrue);

      await repo.clearFocusSkill();
      final clearedSecond = await repo.getSkillById(second.id!);
      expect(clearedSecond?.isFocus, isFalse);
    });

    test('searchSkillsByName returns empty when no skill matches query', () async {
      await repo.createSkill(_draft('Rust Systems'));
      final matches = await repo.searchSkillsByName('Haskell');
      expect(matches, isEmpty);
    });

    test('deleteSkill cascades only target skill sessions and leaves others intact', () async {
      final first = await repo.createSkill(_draft('Rust'));
      final second = await repo.createSkill(_draft('Go'));
      final db = await dbHelper.database;
      await db.insert(DatabaseHelper.tableSessions, {
        'skill_id': first.id,
        'practiced_at_ms': 1700000000000,
        'duration_minutes': 20,
        'notes': 'a',
        'rating': 4,
        'source': 'manual',
        'created_at_ms': 1700000000000,
      });
      await db.insert(DatabaseHelper.tableSessions, {
        'skill_id': second.id,
        'practiced_at_ms': 1700000000000,
        'duration_minutes': 30,
        'notes': 'b',
        'rating': 5,
        'source': 'manual',
        'created_at_ms': 1700000000000,
      });

      await repo.deleteSkill(first.id!);
      final remaining = await db.query(DatabaseHelper.tableSessions);
      expect(remaining.length, 1);
      expect(remaining.first['skill_id'], second.id);
    });
  });
}
