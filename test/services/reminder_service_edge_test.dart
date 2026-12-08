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
  int? id,
  String name, {
  bool reminderEnabled = true,
  int dailyTarget = 30,
  int? hour,
  int? minute,
}) => Skill(
  id: id,
  name: name,
  category: 'Music',
  colorValue: 0xFFF59E0B,
  iconKey: 'music_note',
  dailyTargetMinutes: dailyTarget,
  weeklyTargetMinutes: 150,
  reminderEnabled: reminderEnabled,
  reminderHour: hour,
  reminderMinute: minute,
  createdAtMs: 1,
  updatedAtMs: 1,
);

PracticeSession _session(int skillId, DateTime dt) {
  final ms = SkillDateUtils.toUtcMillis(dt);
  return PracticeSession(
    id: 1,
    skillId: skillId,
    practicedAtMs: ms,
    durationMinutes: 25,
    rating: 4,
    createdAtMs: ms,
  );
}

void main() {
  group('ReminderService & TimezoneHelper edge cases', () {
    late FakeNotificationAdapter adapter;
    late ReminderService service;
    late tz.TZDateTime now;

    setUp(() {
      TimezoneHelper.initializeLocalTimeZone();
      adapter = FakeNotificationAdapter();
      service = ReminderService(adapter);
      now = tz.TZDateTime(tz.local, 2026, 12, 8, 14, 0);
    });

    test('skips skills with null id safely during syncReminders', () async {
      await service.syncReminders(
        settings: const AppSettings(globalReminderEnabled: true),
        skills: [_skill(null, 'Unsaved')],
        sessions: const [],
        now: now,
      );
      expect(adapter.scheduled.keys, [ReminderService.globalNotificationId]);
    });

    test('uses custom reminderHour and reminderMinute when set on skill', () async {
      await service.syncReminders(
        settings: const AppSettings(
          globalReminderEnabled: true,
          globalReminderHour: 20,
          globalReminderMinute: 0,
        ),
        skills: [_skill(1, 'Guitar', hour: 17, minute: 45)],
        sessions: const [],
        now: now,
      );
      final rec = adapter.scheduled[ReminderService.notificationIdForSkill(1)]!;
      expect(rec.scheduledDate.hour, 17);
      expect(rec.scheduledDate.minute, 45);
    });

    test('falls back to global time when skill has only reminderHour without minute', () async {
      await service.syncReminders(
        settings: const AppSettings(
          globalReminderEnabled: true,
          globalReminderHour: 21,
          globalReminderMinute: 15,
        ),
        skills: [_skill(1, 'Guitar', hour: 17, minute: null)],
        sessions: const [],
        now: now,
      );
      final rec = adapter.scheduled[ReminderService.notificationIdForSkill(1)]!;
      expect(rec.scheduledDate.hour, 21);
      expect(rec.scheduledDate.minute, 15);
    });

    test('omits target hint when skill dailyTargetMinutes is 0', () async {
      await service.syncReminders(
        settings: const AppSettings(globalReminderEnabled: true),
        skills: [_skill(1, 'Sketching', dailyTarget: 0)],
        sessions: const [],
        now: now,
      );
      final rec = adapter.scheduled[ReminderService.notificationIdForSkill(1)]!;
      expect(rec.body, isNot(contains('goal')));
    });

    test('keeps global reminder scheduled today when 1 of 2 skills lacks today session', () async {
      await service.syncReminders(
        settings: const AppSettings(
          globalReminderEnabled: true,
          globalReminderHour: 20,
          globalReminderMinute: 0,
        ),
        skills: [_skill(1, 'Guitar'), _skill(2, 'Coding')],
        sessions: [_session(1, DateTime(2026, 12, 8, 9, 0))],
        now: now,
      );
      final global = adapter.scheduled[ReminderService.globalNotificationId]!;
      expect(global.scheduledDate.day, 8);
    });

    test('schedules global nudge for empty skills list with onboarding copy', () async {
      await service.syncReminders(
        settings: const AppSettings(
          globalReminderEnabled: true,
          globalReminderHour: 20,
          globalReminderMinute: 0,
        ),
        skills: const [],
        sessions: const [],
        now: now,
      );
      final global = adapter.scheduled[ReminderService.globalNotificationId]!;
      expect(global.body, contains('Add a skill'));
    });

    test('handles mixed enabled/disabled skills and practiced/unpracticed states', () async {
      await service.syncReminders(
        settings: const AppSettings(
          globalReminderEnabled: true,
          globalReminderHour: 20,
          globalReminderMinute: 0,
        ),
        skills: [
          _skill(1, 'Guitar', reminderEnabled: true),
          _skill(2, 'Coding', reminderEnabled: true),
          _skill(3, 'Reading', reminderEnabled: false),
        ],
        sessions: [_session(1, DateTime(2026, 12, 8, 10, 0))],
        now: now,
      );
      expect(adapter.scheduled[ReminderService.notificationIdForSkill(1)]!.scheduledDate.day, 9);
      expect(adapter.scheduled[ReminderService.notificationIdForSkill(2)]!.scheduledDate.day, 8);
      expect(adapter.cancelledIds, contains(ReminderService.notificationIdForSkill(3)));
    });

    test('rolls per-skill reminder to tomorrow when today time already passed', () async {
      await service.syncReminders(
        settings: const AppSettings(globalReminderEnabled: true),
        skills: [_skill(1, 'Guitar', hour: 9, minute: 0)],
        sessions: const [],
        now: now, // 14:00
      );
      final rec = adapter.scheduled[ReminderService.notificationIdForSkill(1)]!;
      expect(rec.scheduledDate.day, 9);
    });

    test('practiced yesterday does not skip today reminder', () async {
      await service.syncReminders(
        settings: const AppSettings(
          globalReminderEnabled: true,
          globalReminderHour: 20,
          globalReminderMinute: 0,
        ),
        skills: [_skill(1, 'Guitar')],
        sessions: [_session(1, DateTime(2026, 12, 7, 21, 0))],
        now: now,
      );
      final rec = adapter.scheduled[ReminderService.notificationIdForSkill(1)]!;
      expect(rec.scheduledDate.day, 8);
    });

    test('notificationIdForSkill maps distinct skill ids uniquely above base', () {
      expect(ReminderService.notificationIdForSkill(1), 1001);
      expect(ReminderService.notificationIdForSkill(42), 1042);
      expect(
        ReminderService.notificationIdForSkill(1),
        isNot(ReminderService.globalNotificationId),
      );
    });

    test('initialize delegates to adapter.initialize', () async {
      expect(adapter.initialized, isFalse);
      await service.initialize();
      expect(adapter.initialized, isTrue);
    });

    test('requestPermissions returns adapter permission status', () async {
      adapter.permissionGranted = false;
      expect(await service.requestPermissions(), isFalse);
      adapter.permissionGranted = true;
      expect(await service.requestPermissions(), isTrue);
    });

    test('TimezoneHelper handles month rollover from Dec 31 to Jan 1', () {
      final dec31 = tz.TZDateTime(tz.local, 2026, 12, 31, 22, 0);
      final next = TimezoneHelper.nextScheduledDateTime(
        hour: 8,
        minute: 0,
        now: dec31,
      );
      expect(next.year, 2027);
      expect(next.month, 1);
      expect(next.day, 1);
    });

    test('TimezoneHelper resolveLocationForOffset matches UTC on 0 offset', () {
      final loc = TimezoneHelper.resolveLocationForOffset(
        offsetMs: 0,
        zoneName: 'UTC',
      );
      expect(loc.currentTimeZone.offset, Duration.zero);
    });

    test('skill reminder payload encodes skill id cleanly', () async {
      await service.syncReminders(
        settings: const AppSettings(globalReminderEnabled: true),
        skills: [_skill(5, 'Piano')],
        sessions: const [],
        now: now,
      );
      expect(
        adapter.scheduled[ReminderService.notificationIdForSkill(5)]!.payload,
        'skill:5',
      );
      expect(
        adapter.scheduled[ReminderService.globalNotificationId]!.payload,
        'global',
      );
    });
  });
}
