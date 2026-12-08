import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/models/app_settings.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/models/session_filter.dart';
import 'package:skilllog/services/notification_adapter.dart';
import 'package:skilllog/services/reminder_service.dart';
import 'package:skilllog/state/skill_log_controller.dart';
import '../helpers/test_db_helper.dart';

void main() {
  group('SkillLogController sessions, streaks & settings', () {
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

    test('logging and deleting sessions recomputes streaks and totals immediately', () async {
      final skill = await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );

      final s1 = await controller.logSession(
        skillId: skill.id!,
        practicedAt: DateTime(2026, 12, 7, 19, 0),
        durationMinutes: 25,
        notes: 'Yesterday chords',
        rating: 4,
      );
      final s2 = await controller.logSession(
        skillId: skill.id!,
        practicedAt: DateTime(2026, 12, 8, 9, 0),
        durationMinutes: 35,
        notes: 'Today scales',
        rating: 5,
        source: SessionSource.timer,
      );

      var stats = controller.statsForSkill(skill);
      expect(stats.currentStreak, 2);
      expect(stats.bestStreak, 2);
      expect(stats.minutesToday, 35);
      expect(controller.dashboardSummary.dailyTargetsHit, 1);

      await controller.deleteSession(s1.id!);
      stats = controller.statsForSkill(skill);
      expect(stats.currentStreak, 1);
      expect(stats.bestStreak, 1);
      expect(stats.totalMinutes, 35);

      await controller.updateSession(s2.copyWith(durationMinutes: 20));
      expect(controller.statsForSkill(skill).minutesToday, 20);
      expect(controller.dashboardSummary.dailyTargetsHit, 0);
    });

    test('filterSessions filters by query, skill, and date range', () async {
      final guitar = await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );
      await controller.logSession(
        skillId: guitar.id!,
        practicedAt: DateTime(2026, 12, 8, 10, 0),
        durationMinutes: 30,
        notes: 'Blues riff',
        rating: 5,
      );

      final filtered = controller.filterSessions(
        const SessionFilter(query: 'blues', dateRange: DateRangeFilter.today),
      );
      expect(filtered.length, 1);
    });

    test('updateSettings syncs reminders and clearAllData wipes everything', () async {
      final skill = await controller.addSkill(
        name: 'Coding',
        category: 'Coding',
        colorValue: 0xFF14B8A6,
        iconKey: 'code',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
        reminderEnabled: true,
      );

      await controller.updateSettings(
        const AppSettings(
          globalReminderEnabled: true,
          globalReminderHour: 21,
          globalReminderMinute: 15,
        ),
      );

      expect(
        notifications.scheduled.containsKey(
          ReminderService.notificationIdForSkill(skill.id!),
        ),
        isTrue,
      );

      await controller.clearAllData();
      expect(controller.skills, isEmpty);
      expect(controller.sessions, isEmpty);
      expect(controller.settings, const AppSettings());
      expect(notifications.scheduled, isEmpty);
    });

    test('updateSettings only requests notification permission on false->true transition', () async {
      expect(notifications.permissionRequestCount, 0);
      await controller.updateSettings(
        const AppSettings(globalReminderEnabled: true),
      );
      expect(notifications.permissionRequestCount, 1);

      await controller.updateSettings(
        const AppSettings(
          globalReminderEnabled: true,
          globalReminderHour: 18,
        ),
      );
      expect(notifications.permissionRequestCount, 1);
    });

    test('deleteSession updates globalStats and removes bestDay when last session removed', () async {
      final skill = await controller.addSkill(
        name: 'Piano',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'piano',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );
      final s = await controller.logSession(
        skillId: skill.id!,
        practicedAt: DateTime(2026, 12, 8, 9, 0),
        durationMinutes: 45,
        rating: 5,
      );
      expect(controller.globalStats.totalMinutes, 45);
      expect(controller.globalStats.bestDay, isNotNull);

      await controller.deleteSession(s.id!);
      expect(controller.globalStats.totalSessions, 0);
      expect(controller.globalStats.bestDay, isNull);
    });
  });
}
