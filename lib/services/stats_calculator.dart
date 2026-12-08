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

  /// Computes global analytics across all [skills] and [sessions].
  static GlobalStats computeGlobalStats(
    List<Skill> skills,
    List<PracticeSession> sessions, {
    int weekStartDay = DateTime.monday,
    DateTime? now,
  }) {
    if (sessions.isEmpty) {
      return GlobalStats.empty;
    }

    var totalMinutes = 0;
    final minutesByDay = <DateTime, ({int minutes, int count})>{};
    final minutesBySkillId = <int, ({int minutes, int count})>{};

    for (final session in sessions) {
      totalMinutes += session.durationMinutes;

      final day = SkillDateUtils.localDayFromUtcMillis(session.practicedAtMs);
      final dayAgg = minutesByDay[day];
      minutesByDay[day] = (
        minutes: (dayAgg?.minutes ?? 0) + session.durationMinutes,
        count: (dayAgg?.count ?? 0) + 1,
      );

      final skillAgg = minutesBySkillId[session.skillId];
      minutesBySkillId[session.skillId] = (
        minutes: (skillAgg?.minutes ?? 0) + session.durationMinutes,
        count: (skillAgg?.count ?? 0) + 1,
      );
    }

    DailyTotal? bestDay;
    for (final entry in minutesByDay.entries) {
      final candidate = DailyTotal(
        dayLocal: entry.key,
        totalMinutes: entry.value.minutes,
        sessionCount: entry.value.count,
      );
      if (bestDay == null ||
          candidate.totalMinutes > bestDay.totalMinutes ||
          (candidate.totalMinutes == bestDay.totalMinutes &&
              candidate.dayLocal.isAfter(bestDay.dayLocal))) {
        bestDay = candidate;
      }
    }

    final breakdown = <SkillMinuteBreakdown>[];
    for (final skill in skills) {
      final id = skill.id;
      if (id == null) continue;
      final agg = minutesBySkillId[id];
      final mins = agg?.minutes ?? 0;
      final cnt = agg?.count ?? 0;
      if (mins == 0 && cnt == 0) continue;
      breakdown.add(
        SkillMinuteBreakdown(
          skill: skill,
          totalMinutes: mins,
          sessionCount: cnt,
          share: totalMinutes == 0 ? 0.0 : mins / totalMinutes,
        ),
      );
    }
    breakdown.sort((a, b) => b.totalMinutes.compareTo(a.totalMinutes));

    final overallLongest = StreakCalculator.computeOverallLongestStreak(
      skills,
      sessions,
    );

    final weeklyList = computeWeeklyMinutesLast8Weeks(
      sessions,
      weekStartDay: weekStartDay,
      now: now,
    );
    final monthlyList = computeMonthlyTotals(sessions);

    return GlobalStats(
      totalMinutes: totalMinutes,
      totalSessions: sessions.length,
      averageSessionLength: totalMinutes / sessions.length,
      bestDay: bestDay,
      overallLongestStreak: overallLongest,
      minutesPerSkill: breakdown,
      weeklyMinutesLast8Weeks: weeklyList,
      monthlyTotals: monthlyList,
    );
  }

  /// Returns weekly totals for the last 8 weeks (oldest -> current week).
  static List<WeeklyTotal> computeWeeklyMinutesLast8Weeks(
    Iterable<PracticeSession> sessions, {
    int weekStartDay = DateTime.monday,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final currentWeekStart = SkillDateUtils.startOfLocalWeek(
      ref,
      weekStartDay: weekStartDay,
    );

    final weekStarts = List<DateTime>.generate(
      8,
      (i) => SkillDateUtils.addLocalDays(currentWeekStart, (i - 7) * 7),
    );
    final earliestStart = weekStarts.first;
    final latestEnd = SkillDateUtils.addLocalDays(currentWeekStart, 7);

    final buckets = <DateTime, ({int minutes, int count})>{
      for (final start in weekStarts) start: (minutes: 0, count: 0),
    };

    for (final session in sessions) {
      final localDt = SkillDateUtils.toLocalFromUtcMillis(session.practicedAtMs);
      if (localDt.isBefore(earliestStart) || !localDt.isBefore(latestEnd)) {
        continue;
      }
      final wStart = SkillDateUtils.startOfLocalWeek(
        localDt,
        weekStartDay: weekStartDay,
      );
      final existing = buckets[wStart];
      if (existing != null) {
        buckets[wStart] = (
          minutes: existing.minutes + session.durationMinutes,
          count: existing.count + 1,
        );
      }
    }

    return weekStarts
        .map(
          (w) => WeeklyTotal(
            weekStartLocal: w,
            totalMinutes: buckets[w]!.minutes,
            sessionCount: buckets[w]!.count,
          ),
        )
        .toList();
  }

  /// Returns monthly totals sorted newest month first.
  static List<MonthlyTotal> computeMonthlyTotals(
    Iterable<PracticeSession> sessions,
  ) {
    final buckets = <(int, int), ({int minutes, int count})>{};
    for (final session in sessions) {
      final localDt = SkillDateUtils.toLocalFromUtcMillis(session.practicedAtMs);
      final key = (localDt.year, localDt.month);
      final existing = buckets[key];
      buckets[key] = (
        minutes: (existing?.minutes ?? 0) + session.durationMinutes,
        count: (existing?.count ?? 0) + 1,
      );
    }

    final result = buckets.entries
        .map(
          (e) => MonthlyTotal(
            year: e.key.$1,
            month: e.key.$2,
            totalMinutes: e.value.minutes,
            sessionCount: e.value.count,
          ),
        )
        .toList();
    result.sort((a, b) {
      final yearCmp = b.year.compareTo(a.year);
      if (yearCmp != 0) return yearCmp;
      return b.month.compareTo(a.month);
    });
    return result;
  }
}
