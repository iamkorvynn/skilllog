import 'package:timezone/timezone.dart' as tz;

import '../models/app_settings.dart';
import '../models/practice_session.dart';
import '../models/skill.dart';
import 'goal_calculator.dart';
import 'notification_adapter.dart';
import 'timezone_helper.dart';

/// Coordinates daily practice reminder notifications for skills and global settings.
class ReminderService {
  ReminderService(this._adapter);

  final NotificationAdapter _adapter;

  static const int globalNotificationId = 100000;
  static const int skillNotificationIdBase = 1000;

  static int notificationIdForSkill(int skillId) =>
      skillNotificationIdBase + skillId;

  Future<void> initialize() => _adapter.initialize();

  Future<bool> requestPermissions() => _adapter.requestPermissions();

  /// Re-syncs all pending reminders from current [settings], [skills], and [sessions].
  ///
  /// - When global reminders are off, cancels all notifications.
  /// - When global reminders are on:
  ///   - Skills with `reminderEnabled == true` and no session today get nudged
  ///     today (if time hasn't passed) or tomorrow; skills already practiced
  ///     today skip today and schedule starting tomorrow.
  ///   - Skills with `reminderEnabled == false` have their per-skill reminder cancelled.
  ///   - Global reminder nudges when any skill (or no skills yet) still needs
  ///     practice today, otherwise starts tomorrow.
  Future<void> syncReminders({
    required AppSettings settings,
    required List<Skill> skills,
    required List<PracticeSession> sessions,
    tz.TZDateTime? now,
  }) async {
    await _adapter.initialize();
    TimezoneHelper.initializeLocalTimeZone();

    if (!settings.globalReminderEnabled) {
      await _adapter.cancelAll();
      return;
    }

    final currentTzNow = now ?? tz.TZDateTime.now(tz.local);
    final localRef = DateTime(
      currentTzNow.year,
      currentTzNow.month,
      currentTzNow.day,
      currentTzNow.hour,
      currentTzNow.minute,
    );

    var anySkillPracticedToday = false;
    var anySkillMissingToday = false;

    for (final skill in skills) {
      final skillId = skill.id;
      if (skillId == null) continue;

      final practicedToday = GoalCalculator.hasSessionToday(
        skillId,
        sessions,
        now: localRef,
      );
      if (practicedToday) {
        anySkillPracticedToday = true;
      } else {
        anySkillMissingToday = true;
      }

      final notifId = notificationIdForSkill(skillId);
      if (!skill.reminderEnabled) {
        await _adapter.cancel(notifId);
        continue;
      }

      final hour = skill.hasCustomReminderTime
          ? skill.reminderHour!
          : settings.globalReminderHour;
      final minute = skill.hasCustomReminderTime
          ? skill.reminderMinute!
          : settings.globalReminderMinute;
      final nextDate = TimezoneHelper.nextScheduledDateTime(
        hour: hour,
        minute: minute,
        skipToday: practicedToday,
        now: currentTzNow,
      );

      final targetHint = skill.dailyTargetMinutes > 0
          ? ' (${skill.dailyTargetMinutes}m goal)'
          : '';
      final body = practicedToday
          ? 'Keep your ${skill.name} streak going tomorrow!'
          : 'No ${skill.name} session logged yet today$targetHint — time to practice!';

      await _adapter.scheduleDaily(
        id: notifId,
        title: 'Practice ${skill.name}',
        body: body,
        scheduledDate: nextDate,
        payload: 'skill:$skillId',
      );
    }

    final skipGlobalToday =
        skills.isNotEmpty && anySkillPracticedToday && !anySkillMissingToday;
    final globalDate = TimezoneHelper.nextScheduledDateTime(
      hour: settings.globalReminderHour,
      minute: settings.globalReminderMinute,
      skipToday: skipGlobalToday,
      now: currentTzNow,
    );

    await _adapter.scheduleDaily(
      id: globalNotificationId,
      title: 'SkillLog Practice Nudge',
      body: skills.isEmpty
          ? 'Add a skill and start building your practice streak!'
          : 'Take a few minutes to log a practice session today.',
      scheduledDate: globalDate,
      payload: 'global',
    );
  }

  Future<void> cancelSkillReminder(int skillId) async {
    await _adapter.cancel(notificationIdForSkill(skillId));
  }

  Future<void> cancelAll() async {
    await _adapter.cancelAll();
  }
}
