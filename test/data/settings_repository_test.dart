import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/data/session_repository.dart';
import 'package:skilllog/data/settings_repository.dart';
import 'package:skilllog/data/skill_repository.dart';
import 'package:skilllog/models/app_settings.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/models/skill.dart';
import '../helpers/test_db_helper.dart';

void main() {
  group('SettingsRepository', () {
    late DatabaseHelper dbHelper;
    late SettingsRepository settingsRepo;
    late SkillRepository skillRepo;
    late SessionRepository sessionRepo;

    setUp(() async {
      dbHelper = await createTestDatabaseHelper();
      settingsRepo = SettingsRepository(dbHelper);
      skillRepo = SkillRepository(dbHelper);
      sessionRepo = SessionRepository(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('loadSettings returns default settings on fresh database', () async {
      final loaded = await settingsRepo.loadSettings();
      expect(loaded, const AppSettings());
    });

    test('saveSettings persists and updates settings row id=1', () async {
      const updated = AppSettings(
        globalReminderEnabled: true,
        globalReminderHour: 9,
        globalReminderMinute: 15,
        weekStartDay: DateTime.sunday,
        themeMode: ThemeMode.light,
      );
      await settingsRepo.saveSettings(updated);
      expect(await settingsRepo.loadSettings(), updated);

      final second = updated.copyWith(globalReminderHour: 21);
      await settingsRepo.saveSettings(second);
      expect(await settingsRepo.loadSettings(), second);
    });

    test('clearAllData removes all skills, sessions, and resets settings', () async {
      final skill = await skillRepo.createSkill(
        const Skill(
          name: 'Sketching',
          category: 'Design',
          colorValue: 0xFFEC4899,
          iconKey: 'brush',
          dailyTargetMinutes: 20,
          weeklyTargetMinutes: 100,
          createdAtMs: 1700000000000,
          updatedAtMs: 1700000000000,
        ),
      );
      await sessionRepo.createSession(
        PracticeSession(
          skillId: skill.id!,
          practicedAtMs: 1700000100000,
          durationMinutes: 25,
          rating: 5,
          createdAtMs: 1700000100000,
        ),
      );
      await settingsRepo.saveSettings(
        const AppSettings(globalReminderEnabled: true),
      );

      await settingsRepo.clearAllData();

      expect(await skillRepo.getAllSkills(), isEmpty);
      expect(await sessionRepo.getAllSessions(), isEmpty);
      expect(await settingsRepo.loadSettings(), const AppSettings());
    });

    test('persists system theme mode and all 7 week start days', () async {
      for (var day = DateTime.monday; day <= DateTime.sunday; day++) {
        final s = AppSettings(
          weekStartDay: day,
          themeMode: ThemeMode.system,
        );
        await settingsRepo.saveSettings(s);
        final loaded = await settingsRepo.loadSettings();
        expect(loaded.weekStartDay, day);
        expect(loaded.themeMode, ThemeMode.system);
      }
    });
  });
}
