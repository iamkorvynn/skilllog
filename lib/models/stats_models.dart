import 'practice_session.dart';
import 'skill.dart';

/// Streak counts for a skill or across practice history.
class StreakInfo {
  const StreakInfo({
    required this.currentStreak,
    required this.longestStreak,
  });

  final int currentStreak;
  final int longestStreak;

  static const StreakInfo zero = StreakInfo(currentStreak: 0, longestStreak: 0);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is StreakInfo &&
            other.currentStreak == currentStreak &&
            other.longestStreak == longestStreak);
  }

  @override
  int get hashCode => Object.hash(currentStreak, longestStreak);
}

/// Aggregated statistics and target progress for a single skill.
class SkillStats {
  const SkillStats({
    required this.skillId,
    required this.totalMinutes,
    required this.sessionCount,
    required this.averageMinutes,
    required this.currentStreak,
    required this.bestStreak,
    required this.minutesToday,
    required this.minutesThisWeek,
    required this.dailyTargetMinutes,
    required this.weeklyTargetMinutes,
    required this.practicedToday,
  });

  final int skillId;
  final int totalMinutes;
  final int sessionCount;
  final double averageMinutes;
  final int currentStreak;
  final int bestStreak;
  final int minutesToday;
  final int minutesThisWeek;
  final int dailyTargetMinutes;
  final int weeklyTargetMinutes;
  final bool practicedToday;

  double get dailyProgress => dailyTargetMinutes <= 0
      ? 0.0
      : (minutesToday / dailyTargetMinutes).clamp(0.0, 1.0);

  double get weeklyProgress => weeklyTargetMinutes <= 0
      ? 0.0
      : (minutesThisWeek / weeklyTargetMinutes).clamp(0.0, 1.0);

  bool get dailyTargetMet =>
      dailyTargetMinutes > 0 && minutesToday >= dailyTargetMinutes;

  bool get weeklyTargetMet =>
      weeklyTargetMinutes > 0 && minutesThisWeek >= weeklyTargetMinutes;
}

/// Minutes and session count for a single calendar week.
class WeeklyTotal {
  const WeeklyTotal({
    required this.weekStartLocal,
    required this.totalMinutes,
    required this.sessionCount,
  });

  final DateTime weekStartLocal;
  final int totalMinutes;
  final int sessionCount;
}

/// Minutes and session count for a single calendar month.
class MonthlyTotal {
  const MonthlyTotal({
    required this.year,
    required this.month,
    required this.totalMinutes,
    required this.sessionCount,
  });

  final int year;
  final int month;
  final int totalMinutes;
  final int sessionCount;

  DateTime get monthStartLocal => DateTime(year, month, 1);
}

/// Minutes and session count for a single local calendar day.
class DailyTotal {
  const DailyTotal({
    required this.dayLocal,
    required this.totalMinutes,
    required this.sessionCount,
  });

  final DateTime dayLocal;
  final int totalMinutes;
  final int sessionCount;
}

/// Per-skill share of total practice time.
class SkillMinuteBreakdown {
  const SkillMinuteBreakdown({
    required this.skill,
    required this.totalMinutes,
    required this.sessionCount,
    required this.share,
  });

  final Skill skill;
  final int totalMinutes;
  final int sessionCount;
  final double share;
}

/// Aggregated statistics across all skills and sessions.
class GlobalStats {
  const GlobalStats({
    required this.totalMinutes,
    required this.totalSessions,
    required this.averageSessionLength,
    required this.bestDay,
    required this.overallLongestStreak,
    required this.minutesPerSkill,
    required this.weeklyMinutesLast8Weeks,
    required this.monthlyTotals,
  });

  final int totalMinutes;
  final int totalSessions;
  final double averageSessionLength;
  final DailyTotal? bestDay;
  final int overallLongestStreak;
  final List<SkillMinuteBreakdown> minutesPerSkill;
  final List<WeeklyTotal> weeklyMinutesLast8Weeks;
  final List<MonthlyTotal> monthlyTotals;

  static const GlobalStats empty = GlobalStats(
    totalMinutes: 0,
    totalSessions: 0,
    averageSessionLength: 0,
    bestDay: null,
    overallLongestStreak: 0,
    minutesPerSkill: <SkillMinuteBreakdown>[],
    weeklyMinutesLast8Weeks: <WeeklyTotal>[],
    monthlyTotals: <MonthlyTotal>[],
  );
}

/// Summary data displayed on the Dashboard screen.
class DashboardSummary {
  const DashboardSummary({
    required this.todayTotalMinutes,
    required this.todaySessionCount,
    required this.dailyTargetsHit,
    required this.dailyTargetsTotal,
    required this.overallLongestStreak,
    required this.focusSkill,
    required this.focusSkillStats,
    required this.recentSessions,
  });

  final int todayTotalMinutes;
  final int todaySessionCount;
  final int dailyTargetsHit;
  final int dailyTargetsTotal;
  final int overallLongestStreak;
  final Skill? focusSkill;
  final SkillStats? focusSkillStats;
  final List<PracticeSession> recentSessions;
}
