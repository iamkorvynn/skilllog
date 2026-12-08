import '../core/utils/date_utils.dart';
import '../models/practice_session.dart';
import '../models/session_filter.dart';

/// Pure filtering and sorting for practice sessions.
class SessionFilterService {
  const SessionFilterService._();

  /// Filters [sessions] by [filter] (skillId, date range, and note text)
  /// and returns them sorted newest first.
  static List<PracticeSession> apply(
    Iterable<PracticeSession> sessions,
    SessionFilter filter, {
    int weekStartDay = DateTime.monday,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final trimmedQuery = filter.query.trim().toLowerCase();

    DateTime? rangeStart;
    DateTime? rangeEndExclusive;
    switch (filter.dateRange) {
      case DateRangeFilter.today:
        rangeStart = SkillDateUtils.startOfLocalDay(ref);
        rangeEndExclusive = SkillDateUtils.addLocalDays(rangeStart, 1);
      case DateRangeFilter.thisWeek:
        rangeStart = SkillDateUtils.startOfLocalWeek(
          ref,
          weekStartDay: weekStartDay,
        );
        rangeEndExclusive = SkillDateUtils.endOfLocalWeekExclusive(
          ref,
          weekStartDay: weekStartDay,
        );
      case DateRangeFilter.thisMonth:
        rangeStart = SkillDateUtils.startOfLocalMonth(ref);
        rangeEndExclusive = SkillDateUtils.endOfLocalMonthExclusive(ref);
      case DateRangeFilter.all:
        rangeStart = null;
        rangeEndExclusive = null;
    }

    final result = <PracticeSession>[];
    for (final session in sessions) {
      if (filter.skillId != null && session.skillId != filter.skillId) {
        continue;
      }
      if (trimmedQuery.isNotEmpty &&
          !session.notes.toLowerCase().contains(trimmedQuery)) {
        continue;
      }
      if (rangeStart != null && rangeEndExclusive != null) {
        final localDt = SkillDateUtils.toLocalFromUtcMillis(
          session.practicedAtMs,
        );
        if (localDt.isBefore(rangeStart) ||
            !localDt.isBefore(rangeEndExclusive)) {
          continue;
        }
      }
      result.add(session);
    }

    result.sort((a, b) {
      final timeCmp = b.practicedAtMs.compareTo(a.practicedAtMs);
      if (timeCmp != 0) return timeCmp;
      return (b.id ?? 0).compareTo(a.id ?? 0);
    });
    return result;
  }
}
