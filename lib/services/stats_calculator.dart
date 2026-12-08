import '../core/utils/date_utils.dart';
import '../models/practice_session.dart';
import '../models/skill.dart';
import '../models/stats_models.dart';
import 'goal_calculator.dart';
import 'streak_calculator.dart';

/// Pure analytics calculator for per-skill and global statistics.
class StatsCalculator {
  const StatsCalculator._();

  /// Computes per-skill metrics, streaks, and today/this-week target progress.
  static SkillStats computeSkillStats(
    Skill skill,
    Iterable<PracticeSession> allSessions, {
    int weekStartDay = DateTime.monday,
    DateTime? now,
  }) {
    final skillId = skill.id;
    if (skillId == null) {
      return SkillStats(
        skillId: -1,
        totalMinutes: 0,
        sessionCount: 0,
        averageMinutes: 0,
        currentStreak: 0,
        bestStreak: 0,
        minutesToday: 0,
        minutesThisWeek: 0,
        dailyTargetMinutes: skill.dailyTargetMinutes,
        weeklyTargetMinutes: skill.weeklyTargetMinutes,
        practicedToday: false,
      );
    }

    final skillSessions =
        allSessions.where((s) => s.skillId == skillId).toList();
    var totalMinutes = 0;
    for (final s in skillSessions) {
      totalMinutes += s.durationMinutes;
    }
    final count = skillSessions.length;
    final avg = count == 0 ? 0.0 : totalMinutes / count;
    final streaks = StreakCalculator.computeStreaksForSkill(
      skillId,
      skillSessions,
      now: now,
    );
    final todayMinutes = GoalCalculator.minutesTodayForSkill(
      skillId,
      skillSessions,
      now: now,
    );
    final weekMinutes = GoalCalculator.minutesThisWeekForSkill(
      skillId,
      skillSessions,
      weekStartDay: weekStartDay,
      now: now,
    );

    return SkillStats(
      skillId: skillId,
      totalMinutes: totalMinutes,
      sessionCount: count,
      averageMinutes: avg,
      currentStreak: streaks.currentStreak,
      bestStreak: streaks.longestStreak,
      minutesToday: todayMinutes,
      minutesThisWeek: weekMinutes,
      dailyTargetMinutes: skill.dailyTargetMinutes,
      weeklyTargetMinutes: skill.weeklyTargetMinutes,
      practicedToday: todayMinutes > 0,
    );
  }
}
