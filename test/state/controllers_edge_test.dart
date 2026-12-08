import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/models/app_settings.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/services/notification_adapter.dart';
import 'package:skilllog/state/skill_log_controller.dart';
import 'package:skilllog/state/timer_controller.dart';
import '../helpers/test_db_helper.dart';

class _ThrowingNotificationAdapter extends FakeNotificationAdapter {
  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required scheduledDate,
    String? payload,
  }) async {
    throw StateError('Simulated platform notification error');
  }
}

void main() {
  group('Controllers edge cases', () {
    late DatabaseHelper dbHelper;
    late FakeNotificationAdapter notifications;
    late SkillLogController controller;

    setUp(() async {
      dbHelper = await createTestDatabaseHelper();
      notifications = FakeNotificationAdapter();
      controller = SkillLogController(
        dbHelper: dbHelper,
        notificationAdapter: notifications,
        clock: () => DateTime(2026, 12, 8, 12, 0),
      );
      await controller.initialize();
    });

    tearDown(() async {
      controller.dispose();
      await dbHelper.close();
    });

    test('TimerController handles multiple pause and resume cycles accurately', () {
      var now = DateTime(2026, 12, 8, 10, 0, 0);
      final timer = TimerController(clock: () => now);
      addTearDown(timer.dispose);

      timer.start(skillId: 1);
      now = now.add(const Duration(seconds: 40));
      timer.pause();
      now = now.add(const Duration(minutes: 5)); // paused
      timer.resume();
      now = now.add(const Duration(seconds: 50));
      timer.pause();
      now = now.add(const Duration(minutes: 2)); // paused
      timer.resume();
      now = now.add(const Duration(seconds: 30));

      expect(timer.elapsed, const Duration(seconds: 120));
      expect(timer.roundedSaveMinutes, 2);
    });

    test('TimerController start with new skillId while paused updates skillId', () {
      final timer = TimerController();
      addTearDown(timer.dispose);

      timer.start(skillId: 1);
      timer.pause();
      timer.start(skillId: 2);
      expect(timer.skillId, 2);
      expect(timer.isRunning, isTrue);
    });

    test('TimerController reset clears accumulated time while running', () {
      var now = DateTime(2026, 12, 8, 10, 0, 0);
      final timer = TimerController(clock: () => now);
      addTearDown(timer.dispose);

      timer.start(skillId: 1);
      now = now.add(const Duration(minutes: 10));
      expect(timer.hasElapsedTime, isTrue);

      timer.reset();
      expect(timer.isIdle, isTrue);
      expect(timer.elapsed, Duration.zero);
      expect(timer.hasElapsedTime, isFalse);
    });

    test('TimerController selectSkill(null) clears selected skill', () {
      final timer = TimerController();
      addTearDown(timer.dispose);

      timer.selectSkill(3);
      expect(timer.skillId, 3);
      timer.selectSkill(null);
      expect(timer.skillId, isNull);
    });

    test('TimerController accumulates over 1 hour cleanly', () {
      var now = DateTime(2026, 12, 8, 10, 0, 0);
      final timer = TimerController(clock: () => now);
      addTearDown(timer.dispose);

      timer.start(skillId: 1);
      now = now.add(const Duration(hours: 1, minutes: 25, seconds: 59));
      expect(timer.stopAndGetMinutes(), 85);
    });

    test('SkillLogController exposes unmodifiable skills and sessions lists', () async {
      final s = await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );
      expect(() => controller.skills.add(s), throwsUnsupportedError);
      expect(() => controller.sessions.clear(), throwsUnsupportedError);
    });

    test('SkillLogController survives notification failure during CRUD', () async {
      final localDb = await createTestDatabaseHelper();
      final resilient = SkillLogController(
        dbHelper: localDb,
        notificationAdapter: _ThrowingNotificationAdapter(),
        clock: () => DateTime(2026, 12, 8, 12, 0),
      );
      await resilient.initialize();
      await resilient.updateSettings(const AppSettings(globalReminderEnabled: true));
      final skill = await resilient.addSkill(
        name: 'Coding',
        category: 'Coding',
        colorValue: 0xFF14B8A6,
        iconKey: 'code',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
        reminderEnabled: true,
      );
      expect(resilient.skills.single.id, skill.id);
      resilient.dispose();
      await localDb.close();
    });

    test('SkillLogController sequential setFocusSkill keeps only one focus', () async {
      final a = await controller.addSkill(
        name: 'A',
        category: 'Other',
        colorValue: 0xFFF59E0B,
        iconKey: 'star',
        dailyTargetMinutes: 10,
        weeklyTargetMinutes: 50,
        isFocus: true,
      );
      final b = await controller.addSkill(
        name: 'B',
        category: 'Other',
        colorValue: 0xFF14B8A6,
        iconKey: 'star',
        dailyTargetMinutes: 10,
        weeklyTargetMinutes: 50,
      );
      await controller.setFocusSkill(b.id!);
      expect(controller.skillById(a.id!)?.isFocus, isFalse);
      expect(controller.skillById(b.id!)?.isFocus, isTrue);
    });

    test('SkillLogController updateSession reassigning skillId updates both skill stats', () async {
      final a = await controller.addSkill(
        name: 'A',
        category: 'Other',
        colorValue: 0xFFF59E0B,
        iconKey: 'star',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );
      final b = await controller.addSkill(
        name: 'B',
        category: 'Other',
        colorValue: 0xFF14B8A6,
        iconKey: 'star',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );
      final session = await controller.logSession(
        skillId: a.id!,
        practicedAt: DateTime(2026, 12, 8, 10, 0),
        durationMinutes: 40,
        rating: 5,
      );
      expect(controller.statsForSkill(a).totalMinutes, 40);
      expect(controller.statsForSkill(b).totalMinutes, 0);

      await controller.updateSession(session.copyWith(skillId: b.id!));
      expect(controller.statsForSkill(a).totalMinutes, 0);
      expect(controller.statsForSkill(b).totalMinutes, 40);
    });

    test('SkillLogController weekStartDay change immediately updates weekly target stats', () async {
      final skill = await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 60,
      );
      // Sunday Dec 6 2026
      await controller.logSession(
        skillId: skill.id!,
        practicedAt: DateTime(2026, 12, 6, 15, 0),
        durationMinutes: 60,
        rating: 4,
      );
      expect(controller.statsForSkill(skill).weeklyTargetMet, isFalse);

      await controller.updateSettings(
        const AppSettings(weekStartDay: DateTime.sunday),
      );
      expect(controller.statsForSkill(skill).weeklyTargetMet, isTrue);
    });

    test('SkillLogController reload after reopening database preserves all persisted records', () async {
      final skill = await controller.addSkill(
        name: 'Rust',
        category: 'Coding',
        colorValue: 0xFF14B8A6,
        iconKey: 'code',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );
      await controller.logSession(
        skillId: skill.id!,
        practicedAt: DateTime(2026, 12, 8, 9, 0),
        durationMinutes: 45,
        rating: 5,
        source: SessionSource.timer,
      );
      await controller.updateSettings(const AppSettings(themeMode: ThemeMode.light));

      final freshController = SkillLogController(
        dbHelper: dbHelper,
        notificationAdapter: notifications,
        clock: () => DateTime(2026, 12, 8, 12, 0),
      );
      await freshController.initialize();
      expect(freshController.skills.single.name, 'Rust');
      expect(freshController.sessions.single.source, SessionSource.timer);
      expect(freshController.settings.themeMode, ThemeMode.light);
      freshController.dispose();
    });

    test('SkillLogController trims session notes on logSession and updateSession', () async {
      final skill = await controller.addSkill(
        name: 'Piano',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'piano',
        dailyTargetMinutes: 20,
        weeklyTargetMinutes: 100,
      );
      final s = await controller.logSession(
        skillId: skill.id!,
        practicedAt: DateTime(2026, 12, 8, 9, 0),
        durationMinutes: 20,
        notes: '  Hanons  ',
        rating: 4,
      );
      expect(s.notes, 'Hanons');

      final updated = await controller.updateSession(s.copyWith(notes: '  Bach  '));
      expect(updated.notes, 'Bach');
    });

    test('SkillLogController dashboardSummary updates dailyTargetsHit on log and delete', () async {
      final skill = await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );
      expect(controller.dashboardSummary.dailyTargetsHit, 0);
      final s = await controller.logSession(
        skillId: skill.id!,
        practicedAt: DateTime(2026, 12, 8, 9, 0),
        durationMinutes: 30,
        rating: 5,
      );
      expect(controller.dashboardSummary.dailyTargetsHit, 1);

      await controller.deleteSession(s.id!);
      expect(controller.dashboardSummary.dailyTargetsHit, 0);
    });

    test('SkillLogController clearAllData resets focus, stats, and timer-ready empty state', () async {
      final skill = await controller.addSkill(
        name: 'Yoga',
        category: 'Fitness',
        colorValue: 0xFF10B981,
        iconKey: 'self_improvement',
        dailyTargetMinutes: 20,
        weeklyTargetMinutes: 100,
        isFocus: true,
      );
      await controller.logSession(
        skillId: skill.id!,
        practicedAt: DateTime(2026, 12, 8, 8, 0),
        durationMinutes: 20,
        rating: 5,
      );
      await controller.clearAllData();

      expect(controller.skills, isEmpty);
      expect(controller.sessions, isEmpty);
      expect(controller.focusSkill, isNull);
      expect(controller.globalStats.totalMinutes, 0);
      expect(controller.dashboardSummary.todayTotalMinutes, 0);
    });

    test('SkillLogController notifies listeners on every mutation', () async {
      var notifyCount = 0;
      controller.addListener(() => notifyCount++);

      final skill = await controller.addSkill(
        name: 'Art',
        category: 'Design',
        colorValue: 0xFFEC4899,
        iconKey: 'brush',
        dailyTargetMinutes: 20,
        weeklyTargetMinutes: 100,
      );
      final session = await controller.logSession(
        skillId: skill.id!,
        practicedAt: DateTime(2026, 12, 8, 10, 0),
        durationMinutes: 20,
        rating: 4,
      );
      await controller.deleteSession(session.id!);
      await controller.deleteSkill(skill.id!);

      expect(notifyCount, 4);
    });
  });
}
