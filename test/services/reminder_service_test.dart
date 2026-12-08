import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/date_utils.dart';
import 'package:skilllog/models/app_settings.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/models/skill.dart';
import 'package:skilllog/services/notification_adapter.dart';
import 'package:skilllog/services/reminder_service.dart';
import 'package:skilllog/services/timezone_helper.dart';
import 'package:timezone/timezone.dart' as tz;

Skill _skill(
  int id,
  String name, {
  bool reminderEnabled = true,
  int? hour,
  int? minute,
}) {
  return Skill(
    id: id,
    name: name,
    category: 'Music',
    colorValue: 0xFFF59E0B,
    iconKey: 'music_note',
    dailyTargetMinutes: 30,
    weeklyTargetMinutes: 150,
    reminderEnabled: reminderEnabled,
    reminderHour: hour,
    reminderMinute: minute,
    createdAtMs: 1700000000000,
    updatedAtMs: 1700000000000,
  );
}

void main() {
  group('ReminderService', () {
    late FakeNotificationAdapter adapter;
    late ReminderService service;
    late tz.TZDateTime now;

    setUp(() {
      TimezoneHelper.initializeLocalTimeZone();
      adapter = FakeNotificationAdapter();
      service = ReminderService(adapter);
      now = tz.TZDateTime(tz.local, 2026, 12, 8, 10, 0);
    });

    test('cancels all reminders when globalReminderEnabled is false', () async {
      await service.syncReminders(
        settings: const AppSettings(globalReminderEnabled: false),
        skills: [_skill(1, 'Guitar')],
        sessions: const [],
        now: now,
      );
      expect(adapter.cancelAllCount, 1);
      expect(adapter.scheduled, isEmpty);
    });

    test('schedules skill reminder today when no session logged today', () async {
      await service.syncReminders(
        settings: const AppSettings(
          globalReminderEnabled: true,
          globalReminderHour: 20,
          globalReminderMinute: 0,
        ),
        skills: [_skill(1, 'Guitar', hour: 18, minute: 30)],
        sessions: const [],
        now: now,
      );

      final skillNotif = adapter.scheduled[ReminderService.notificationIdForSkill(1)];
      expect(skillNotif, isNotNull);
      expect(skillNotif!.scheduledDate.day, 8);
      expect(skillNotif.scheduledDate.hour, 18);
      expect(skillNotif.scheduledDate.minute, 30);
      expect(skillNotif.body, contains('No Guitar session logged yet today'));
    });

    test('skips today and schedules tomorrow when skill already practiced today', () async {
      final practicedTodayMs = SkillDateUtils.toUtcMillis(
        DateTime(2026, 12, 8, 9, 0),
      );
      await service.syncReminders(
        settings: const AppSettings(
          globalReminderEnabled: true,
          globalReminderHour: 20,
          globalReminderMinute: 0,
        ),
        skills: [_skill(1, 'Guitar')], // Uses global time 20:00
        sessions: [
          PracticeSession(
            id: 1,
            skillId: 1,
            practicedAtMs: practicedTodayMs,
            durationMinutes: 25,
            rating: 5,
            createdAtMs: practicedTodayMs,
          ),
        ],
        now: now,
      );

      final skillNotif = adapter.scheduled[ReminderService.notificationIdForSkill(1)];
      expect(skillNotif, isNotNull);
      expect(skillNotif!.scheduledDate.day, 9);
      expect(skillNotif.scheduledDate.hour, 20);
      expect(skillNotif.scheduledDate.minute, 0);
    });

    test('cancels per-skill reminder when skill reminderEnabled is false', () async {
      await service.syncReminders(
        settings: const AppSettings(globalReminderEnabled: true),
        skills: [_skill(2, 'Coding', reminderEnabled: false)],
        sessions: const [],
        now: now,
      );
      expect(
        adapter.cancelledIds,
        contains(ReminderService.notificationIdForSkill(2)),
      );
      expect(
        adapter.scheduled.containsKey(ReminderService.notificationIdForSkill(2)),
        isFalse,
      );
      expect(
        adapter.scheduled.containsKey(ReminderService.globalNotificationId),
        isTrue,
      );
    });

    test('includes daily target minutes in nudge body when target is set', () async {
      await service.syncReminders(
        settings: const AppSettings(globalReminderEnabled: true),
        skills: [_skill(1, 'Guitar')],
        sessions: const [],
        now: now,
      );
      final notif = adapter.scheduled[ReminderService.notificationIdForSkill(1)]!;
      expect(notif.body, contains('30m goal'));
    });

    test('skips global reminder today when all skills already practiced today', () async {
      final todayMs = SkillDateUtils.toUtcMillis(DateTime(2026, 12, 8, 8, 0));
      await service.syncReminders(
        settings: const AppSettings(
          globalReminderEnabled: true,
          globalReminderHour: 20,
          globalReminderMinute: 0,
        ),
        skills: [_skill(1, 'Guitar')],
        sessions: [
          PracticeSession(
            id: 1,
            skillId: 1,
            practicedAtMs: todayMs,
            durationMinutes: 20,
            rating: 4,
            createdAtMs: todayMs,
          ),
        ],
        now: now,
      );
      final globalNotif = adapter.scheduled[ReminderService.globalNotificationId]!;
      expect(globalNotif.scheduledDate.day, 9);
    });

    test('cancelSkillReminder and cancelAll delegate to adapter', () async {
      await service.cancelSkillReminder(7);
      await service.cancelAll();
      expect(
        adapter.cancelledIds,
        contains(ReminderService.notificationIdForSkill(7)),
      );
      expect(adapter.cancelAllCount, 1);
    });
  });
}
