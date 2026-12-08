import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/data/skill_repository.dart';
import 'package:skilllog/models/skill.dart';
import '../helpers/test_db_helper.dart';

Skill _draft(String name, {bool isFocus = false}) => Skill(
  name: name,
  category: 'Music',
  colorValue: 0xFFF59E0B,
  iconKey: 'music_note',
  dailyTargetMinutes: 30,
  weeklyTargetMinutes: 150,
  isFocus: isFocus,
  createdAtMs: 1700000000000,
  updatedAtMs: 1700000000000,
);

void main() {
  group('SkillRepository CRUD', () {
    late DatabaseHelper dbHelper;
    late SkillRepository repo;

    setUp(() async {
      dbHelper = await createTestDatabaseHelper();
      repo = SkillRepository(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('createSkill inserts and returns skill with generated id', () async {
      final created = await repo.createSkill(_draft('Guitar'));
      expect(created.id, isNotNull);

      final loaded = await repo.getSkillById(created.id!);
      expect(loaded, created);
    });

    test('createSkill rejects empty skill name', () async {
      await expectLater(
        () => repo.createSkill(_draft('   ')),
        throwsArgumentError,
      );
    });

    test('updateSkill modifies fields cleanly', () async {
      final created = await repo.createSkill(_draft('Piano'));
      final updated = await repo.updateSkill(
        created.copyWith(
          name: 'Jazz Piano',
          dailyTargetMinutes: 45,
          notes: 'Voicings',
        ),
      );

      final loaded = await repo.getSkillById(created.id!);
      expect(loaded, updated);
      expect(loaded?.name, 'Jazz Piano');
      expect(loaded?.dailyTargetMinutes, 45);
    });

    test('deleteSkill removes skill and its sessions', () async {
      final created = await repo.createSkill(_draft('Drums'));
      final db = await dbHelper.database;
      await db.insert(DatabaseHelper.tableSessions, {
        'skill_id': created.id,
        'practiced_at_ms': 1700000000000,
        'duration_minutes': 30,
        'notes': 'Rudiments',
        'rating': 4,
        'source': 'manual',
        'created_at_ms': 1700000000000,
      });

      await repo.deleteSkill(created.id!);
      expect(await repo.getSkillById(created.id!), isNull);
      expect(await db.query(DatabaseHelper.tableSessions), isEmpty);
    });

    test('getSkillById returns null when missing and getAllSkills sorts focus first', () async {
      expect(await repo.getSkillById(999), isNull);
      await repo.createSkill(_draft('Zither'));
      await repo.createSkill(_draft('Acoustic Guitar'));
      await repo.createSkill(_draft('Piano', isFocus: true));

      final all = await repo.getAllSkills();
      expect(all.map((s) => s.name).toList(), [
        'Piano',
        'Acoustic Guitar',
        'Zither',
      ]);
    });

    test('updateSkill rejects missing id, empty name, and switches focus cleanly', () async {
      await expectLater(() => repo.updateSkill(_draft('NoId')), throwsArgumentError);
      final first = await repo.createSkill(_draft('First', isFocus: true));
      final second = await repo.createSkill(_draft('Second'));

      await expectLater(
        () => repo.updateSkill(second.copyWith(name: '   ')),
        throwsArgumentError,
      );

      await repo.updateSkill(second.copyWith(isFocus: true));
      expect((await repo.getSkillById(first.id!))?.isFocus, isFalse);
      expect((await repo.getSkillById(second.id!))?.isFocus, isTrue);
    });
  });
}
