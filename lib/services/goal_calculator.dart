import '../core/utils/date_utils.dart';
import '../models/practice_session.dart';
import '../models/skill.dart';

/// Pure calculations for daily and weekly practice targets.
class GoalCalculator {
  const GoalCalculator._();

  /// Total minutes logged for [skillId] on the local calendar day of [now].
  static int minutesTodayForSkill(
    int skillId,
    Iterable<PracticeSession> sessions, {
    DateTime? now,
  }) {
    final today = SkillDateUtils.startOfLocalDay(now ?? DateTime.now());
    var total = 0;
    for (final session in sessions) {
      if (session.skillId != skillId) continue;
      final sessionDay = SkillDateUtils.localDayFromUtcMillis(session.practicedAtMs);
      if (SkillDateUtils.isSameLocalDay(sessionDay, today)) {
        total += session.durationMinutes;
      }
    }
    return total;
  }

  /// Total minutes logged for [skillId] in the current week containing [now].
  static int minutesThisWeekForSkill(
    int skillId,
    Iterable<PracticeSession> sessions, {
    int weekStartDay = DateTime.monday,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final weekStart = SkillDateUtils.startOfLocalWeek(
      ref,
      weekStartDay: weekStartDay,
    );
    final weekEnd = SkillDateUtils.endOfLocalWeekExclusive(
      ref,
      weekStartDay: weekStartDay,
    );
    var total = 0;
    for (final session in sessions) {
      if (session.skillId != skillId) continue;
      final localDt = SkillDateUtils.toLocalFromUtcMillis(session.practicedAtMs);
      if (!localDt.isBefore(weekStart) && localDt.isBefore(weekEnd)) {
        total += session.durationMinutes;
      }
    }
    return total;
  }

  static bool hasSessionToday(
    int skillId,
    Iterable<PracticeSession> sessions, {
    DateTime? now,
  }) {
    final today = SkillDateUtils.startOfLocalDay(now ?? DateTime.now());
    for (final session in sessions) {
      if (session.skillId != skillId) continue;
      final sessionDay = SkillDateUtils.localDayFromUtcMillis(session.practicedAtMs);
      if (SkillDateUtils.isSameLocalDay(sessionDay, today)) {
        return true;
      }
    }
    return false;
  }

  /// Counts how many skills with a positive daily target met or exceeded it today.
  static ({int hit, int totalWithTarget}) countDailyTargetsHit(
    Iterable<Skill> skills,
    Iterable<PracticeSession> sessions, {
    DateTime? now,
  }) {
    var hit = 0;
    var totalWithTarget = 0;
    for (final skill in skills) {
      final skillId = skill.id;
      if (skillId == null || skill.dailyTargetMinutes <= 0) continue;
      totalWithTarget++;
      final todayMinutes = minutesTodayForSkill(skillId, sessions, now: now);
      if (todayMinutes >= skill.dailyTargetMinutes) {
        hit++;
      }
    }
    return (hit: hit, totalWithTarget: totalWithTarget);
  }
}
