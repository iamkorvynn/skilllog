import '../core/utils/date_utils.dart';
import '../models/practice_session.dart';
import '../models/skill.dart';
import '../models/stats_models.dart';

/// Pure streak calculations recomputed directly from persisted session rows.
class StreakCalculator {
  const StreakCalculator._();

  /// Extracts unique sorted local calendar days (oldest -> newest) that have
  /// at least one session with positive duration.
  static List<DateTime> extractPracticeDays(Iterable<PracticeSession> sessions) {
    final uniqueDays = <DateTime>{};
    for (final session in sessions) {
      if (session.durationMinutes <= 0) continue;
      uniqueDays.add(SkillDateUtils.localDayFromUtcMillis(session.practicedAtMs));
    }
    final sorted = uniqueDays.toList()..sort();
    return sorted;
  }

  /// Computes current streak ending today or yesterday in local calendar days.
  /// A gap day with zero sessions breaks the streak.
  static int computeCurrentStreak(
    Iterable<PracticeSession> sessions, {
    DateTime? now,
  }) {
    final days = extractPracticeDays(sessions);
    if (days.isEmpty) return 0;

    final daySet = days.toSet();
    final today = SkillDateUtils.startOfLocalDay(now ?? DateTime.now());
    final yesterday = SkillDateUtils.addLocalDays(today, -1);

    DateTime cursor;
    if (daySet.contains(today)) {
      cursor = today;
    } else if (daySet.contains(yesterday)) {
      cursor = yesterday;
    } else {
      return 0;
    }

    var streak = 0;
    while (daySet.contains(cursor)) {
      streak++;
      cursor = SkillDateUtils.addLocalDays(cursor, -1);
    }
    return streak;
  }

  /// Computes the longest consecutive local-calendar-day run across all history.
  static int computeLongestStreak(Iterable<PracticeSession> sessions) {
    final days = extractPracticeDays(sessions);
    if (days.isEmpty) return 0;

    var longest = 1;
    var currentRun = 1;
    for (var i = 1; i < days.length; i++) {
      final diff = SkillDateUtils.daysBetweenLocalDates(days[i - 1], days[i]);
      if (diff == 1) {
        currentRun++;
        if (currentRun > longest) {
          longest = currentRun;
        }
      } else {
        currentRun = 1;
      }
    }
    return longest;
  }

  /// Computes both current and longest streaks for [skillId].
  static StreakInfo computeStreaksForSkill(
    int skillId,
    Iterable<PracticeSession> allSessions, {
    DateTime? now,
  }) {
    final skillSessions = allSessions.where((s) => s.skillId == skillId).toList();
    if (skillSessions.isEmpty) {
      return StreakInfo.zero;
    }
    return StreakInfo(
      currentStreak: computeCurrentStreak(skillSessions, now: now),
      longestStreak: computeLongestStreak(skillSessions),
    );
  }

  /// Computes the overall longest streak across all [skills].
  static int computeOverallLongestStreak(
    Iterable<Skill> skills,
    Iterable<PracticeSession> allSessions,
  ) {
    var best = 0;
    for (final skill in skills) {
      final skillId = skill.id;
      if (skillId == null) continue;
      final skillSessions = allSessions.where((s) => s.skillId == skillId);
      final longest = computeLongestStreak(skillSessions);
      if (longest > best) {
        best = longest;
      }
    }
    return best;
  }
}
