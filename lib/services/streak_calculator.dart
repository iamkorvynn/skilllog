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
}
