import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/core/utils/date_utils.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/data/session_repository.dart';
import 'package:skilllog/data/settings_repository.dart';
import 'package:skilllog/data/skill_repository.dart';
import 'package:skilllog/models/app_settings.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/models/skill.dart';
import '../helpers/test_db_helper.dart';

Skill _skill(String name, {bool isFocus = false}) => Skill(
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
  group('Repositories & Database edge cases', () {
    late DatabaseHelper dbHelper;
    late SkillRepository skillRepo;
    late SessionRepository sessionRepo;
    late SettingsRepository settingsRepo;

    setUp(() async {
      dbHelper = await createTestDatabaseHelper();
      skillRepo = SkillRepository(dbHelper);
      sessionRepo = SessionRepository(dbHelper);
      settingsRepo = SettingsRepository(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('searchSkillsByName handles special SQL LIKE characters safely', () async {
      await skillRepo.createSkill(_skill("C++ & Rust's Core"));
      await skillRepo.createSkill(_skill('Guitar'));
      final found = await skillRepo.searchSkillsByName("rust's");
      expect(found.length, 1);
      expect(found.single.name, "C++ & Rust's Core");
    });

    test('getAllSkills orders case-insensitively after focus skill', () async {
      await skillRepo.createSkill(_skill('beta'));
      await skillRepo.createSkill(_skill('Alpha'));
      await skillRepo.createSkill(_skill('gamma', isFocus: true));
      final all = await skillRepo.getAllSkills();
      expect(all.map((s) => s.name).toList(), ['gamma', 'Alpha', 'beta']);
    });

    test('createSkill with isFocus clears existing focus skill automatically', () async {
      final s1 = await skillRepo.createSkill(_skill('First', isFocus: true));
      final s2 = await skillRepo.createSkill(_skill('Second', isFocus: true));
      expect((await skillRepo.getSkillById(s1.id!))?.isFocus, isFalse);
      expect((await skillRepo.getSkillById(s2.id!))?.isFocus, isTrue);
    });

    test('deleteSkill cascades 20 sessions cleanly', () async {
      final s = await skillRepo.createSkill(_skill('Guitar'));
      for (var i = 0; i < 20; i++) {
        await sessionRepo.createSession(
          PracticeSession(
            skillId: s.id!,
            practicedAtMs: 1700000000000 + i * 1000,
            durationMinutes: 15,
            rating: 4,
            createdAtMs: 1700000000000,
          ),
        );
      }
      expect((await sessionRepo.getSessionsForSkill(s.id!)).length, 20);
      await skillRepo.deleteSkill(s.id!);
      expect(await sessionRepo.getAllSessions(), isEmpty);
    });

    test('hasSessionOnLocalDay checks exact local day boundaries 00:00 and 23:59', () async {
      final s = await skillRepo.createSkill(_skill('Guitar'));
      final startOfDay = SkillDateUtils.toUtcMillis(DateTime(2026, 12, 8, 0, 0, 0));
      await sessionRepo.createSession(
        PracticeSession(
          skillId: s.id!,
          practicedAtMs: startOfDay,
          durationMinutes: 10,
          rating: 4,
          createdAtMs: startOfDay,
        ),
      );
      expect(await sessionRepo.hasSessionOnLocalDay(s.id!, DateTime(2026, 12, 8)), isTrue);
      expect(await sessionRepo.hasSessionOnLocalDay(s.id!, DateTime(2026, 12, 7)), isFalse);
      expect(await sessionRepo.hasSessionOnLocalDay(s.id!, DateTime(2026, 12, 9)), isFalse);
    });

    test('getAllSessions orders identical practicedAtMs by id descending', () async {
      final s = await skillRepo.createSkill(_skill('Guitar'));
      final ms = SkillDateUtils.toUtcMillis(DateTime(2026, 12, 8, 12, 0));
      final a = await sessionRepo.createSession(
        PracticeSession(
          skillId: s.id!,
          practicedAtMs: ms,
          durationMinutes: 10,
          rating: 3,
          createdAtMs: ms,
        ),
      );
      final b = await sessionRepo.createSession(
        PracticeSession(
          skillId: s.id!,
          practicedAtMs: ms,
          durationMinutes: 20,
          rating: 5,
          createdAtMs: ms,
        ),
      );
      final all = await sessionRepo.getAllSessions();
      expect(all.map((e) => e.id).toList(), [b.id, a.id]);
    });

    test('SessionRepository preserves SessionSource.timer and notes across round-trip', () async {
      final s = await skillRepo.createSkill(_skill('Guitar'));
      final ms = SkillDateUtils.toUtcMillis(DateTime(2026, 12, 8, 12, 0));
      final created = await sessionRepo.createSession(
        PracticeSession(
          skillId: s.id!,
          practicedAtMs: ms,
          durationMinutes: 35,
          notes: 'Stopwatch run',
          rating: 5,
          source: SessionSource.timer,
          createdAtMs: ms,
        ),
      );
      final restored = await sessionRepo.getSessionById(created.id!);
      expect(restored?.source, SessionSource.timer);
      expect(restored?.notes, 'Stopwatch run');
    });

    test('SessionRepository deleteSession for nonexistent id is a safe no-op', () async {
      await sessionRepo.deleteSession(99999);
      expect(await sessionRepo.getAllSessions(), isEmpty);
    });

    test('SkillRepository deleteSkill for nonexistent id is a safe no-op', () async {
      await skillRepo.deleteSkill(99999);
      expect(await skillRepo.getAllSkills(), isEmpty);
    });

    test('SettingsRepository repeated saves overwrite singleton row cleanly', () async {
      await settingsRepo.saveSettings(const AppSettings(globalReminderHour: 7));
      await settingsRepo.saveSettings(const AppSettings(globalReminderHour: 9));
      await settingsRepo.saveSettings(const AppSettings(themeMode: ThemeMode.light));
      final db = await dbHelper.database;
      final rows = await db.query(DatabaseHelper.tableSettings);
      expect(rows.length, 1);
      expect((await settingsRepo.loadSettings()).themeMode, ThemeMode.light);
    });

    test('SettingsRepository clearAllData is idempotent on already empty database', () async {
      await settingsRepo.clearAllData();
      await settingsRepo.clearAllData();
      expect(await skillRepo.getAllSkills(), isEmpty);
      expect(await sessionRepo.getAllSessions(), isEmpty);
      expect(await settingsRepo.loadSettings(), const AppSettings());
    });

    test('SkillRepository preserves custom reminderHour and reminderMinute', () async {
      final created = await skillRepo.createSkill(
        const Skill(
          name: 'Piano',
          category: 'Music',
          colorValue: 0xFFF59E0B,
          iconKey: 'piano',
          dailyTargetMinutes: 30,
          weeklyTargetMinutes: 150,
          reminderEnabled: true,
          reminderHour: 6,
          reminderMinute: 45,
          createdAtMs: 1,
          updatedAtMs: 1,
        ),
      );
      final loaded = await skillRepo.getSkillById(created.id!);
      expect(loaded?.reminderHour, 6);
      expect(loaded?.reminderMinute, 45);
      expect(loaded?.hasCustomReminderTime, isTrue);
    });

    test('SkillRepository updateSkill can clear custom reminder time to null', () async {
      final created = await skillRepo.createSkill(
        const Skill(
          name: 'Piano',
          category: 'Music',
          colorValue: 0xFFF59E0B,
          iconKey: 'piano',
          dailyTargetMinutes: 30,
          weeklyTargetMinutes: 150,
          reminderEnabled: true,
          reminderHour: 6,
          reminderMinute: 45,
          createdAtMs: 1,
          updatedAtMs: 1,
        ),
      );
      await skillRepo.updateSkill(created.copyWith(clearReminderTime: true));
      final loaded = await skillRepo.getSkillById(created.id!);
      expect(loaded?.reminderHour, isNull);
      expect(loaded?.reminderMinute, isNull);
    });

    test('SessionRepository updateSession can reassign session to another skill', () async {
      final s1 = await skillRepo.createSkill(_skill('Guitar'));
      final s2 = await skillRepo.createSkill(_skill('Bass'));
      final ms = SkillDateUtils.toUtcMillis(DateTime(2026, 12, 8, 12, 0));
      final sess = await sessionRepo.createSession(
        PracticeSession(
          skillId: s1.id!,
          practicedAtMs: ms,
          durationMinutes: 20,
          rating: 4,
          createdAtMs: ms,
        ),
      );
      await sessionRepo.updateSession(sess.copyWith(skillId: s2.id!));
      expect(await sessionRepo.getSessionsForSkill(s1.id!), isEmpty);
      expect((await sessionRepo.getSessionsForSkill(s2.id!)).length, 1);
    });

    test('DatabaseHelper starts with zero rows in all three tables', () async {
      final db = await dbHelper.database;
      expect(await db.query(DatabaseHelper.tableSkills), isEmpty);
      expect(await db.query(DatabaseHelper.tableSessions), isEmpty);
      expect(await db.query(DatabaseHelper.tableSettings), isEmpty);
    });
  });
}
