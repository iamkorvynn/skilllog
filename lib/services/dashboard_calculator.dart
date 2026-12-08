import '../core/utils/date_utils.dart';
import '../models/practice_session.dart';
import '../models/skill.dart';
import '../models/stats_models.dart';
import 'goal_calculator.dart';
import 'stats_calculator.dart';
import 'streak_calculator.dart';

/// Computes the Dashboard summary directly from current skills and sessions.
class DashboardCalculator {
  const DashboardCalculator._();

  static DashboardSummary compute({
    required List<Skill> skills,
    required List<PracticeSession> sessions,
    int weekStartDay = DateTime.monday,
    DateTime? now,
    int recentLimit = 5,
  }) {
    final today = SkillDateUtils.startOfLocalDay(now ?? DateTime.now());
    var todayTotalMinutes = 0;
    var todaySessionCount = 0;

    for (final session in sessions) {
      final day = SkillDateUtils.localDayFromUtcMillis(session.practicedAtMs);
      if (SkillDateUtils.isSameLocalDay(day, today)) {
        todayTotalMinutes += session.durationMinutes;
        todaySessionCount++;
      }
    }

    final targetCounts = GoalCalculator.countDailyTargetsHit(
      skills,
      sessions,
      now: now,
    );

    final overallLongestStreak = StreakCalculator.computeOverallLongestStreak(
      skills,
      sessions,
    );

    Skill? focusSkill;
    for (final skill in skills) {
      if (skill.isFocus) {
        focusSkill = skill;
        break;
      }
    }

    final focusStats = focusSkill == null
        ? null
        : StatsCalculator.computeSkillStats(
            focusSkill,
            sessions,
            weekStartDay: weekStartDay,
            now: now,
          );

    final sortedRecent = List<PracticeSession>.from(sessions)
      ..sort((a, b) {
        final cmp = b.practicedAtMs.compareTo(a.practicedAtMs);
        if (cmp != 0) return cmp;
        return (b.id ?? 0).compareTo(a.id ?? 0);
      });

    return DashboardSummary(
      todayTotalMinutes: todayTotalMinutes,
      todaySessionCount: todaySessionCount,
      dailyTargetsHit: targetCounts.hit,
      dailyTargetsTotal: targetCounts.totalWithTarget,
      overallLongestStreak: overallLongestStreak,
      focusSkill: focusSkill,
      focusSkillStats: focusStats,
      recentSessions: sortedRecent.take(recentLimit).toList(),
    );
  }
}
