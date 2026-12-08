import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/date_utils.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/models/session_filter.dart';
import 'package:skilllog/services/session_filter_service.dart';

PracticeSession _session(
  int id,
  int skillId,
  DateTime dt, {
  String notes = '',
}) {
  final ms = SkillDateUtils.toUtcMillis(dt);
  return PracticeSession(
    id: id,
    skillId: skillId,
    practicedAtMs: ms,
    durationMinutes: 30,
    notes: notes,
    rating: 4,
    createdAtMs: ms,
  );
}

void main() {
  // Tuesday 8 Dec 2026
  final now = DateTime(2026, 12, 8, 15, 0);
  final sessions = [
    _session(1, 1, DateTime(2026, 12, 8, 10, 0), notes: 'Major scales warm up'),
    _session(2, 2, DateTime(2026, 12, 7, 18, 0), notes: 'Dart async streams'),
    _session(3, 1, DateTime(2026, 12, 2, 14, 0), notes: 'Chord inversions'),
    _session(4, 1, DateTime(2026, 11, 25, 9, 0), notes: 'Fingerpicking'),
  ];

  group('SessionFilterService.apply', () {
    test('returns all sessions sorted newest first when filter is default', () {
      final result = SessionFilterService.apply(
        sessions,
        const SessionFilter(),
        now: now,
      );
      expect(result.map((e) => e.id).toList(), [1, 2, 3, 4]);
    });

    test('filters by note text case-insensitively', () {
      final result = SessionFilterService.apply(
        sessions,
        const SessionFilter(query: 'SCALES'),
        now: now,
      );
      expect(result.map((e) => e.id).toList(), [1]);
    });

    test('filters by skillId', () {
      final result = SessionFilterService.apply(
        sessions,
        const SessionFilter(skillId: 2),
        now: now,
      );
      expect(result.map((e) => e.id).toList(), [2]);
    });

    test('filters by date range today, thisWeek, and thisMonth', () {
      final today = SessionFilterService.apply(
        sessions,
        const SessionFilter(dateRange: DateRangeFilter.today),
        now: now,
      );
      expect(today.map((e) => e.id).toList(), [1]);

      final thisWeek = SessionFilterService.apply(
        sessions,
        const SessionFilter(dateRange: DateRangeFilter.thisWeek),
        weekStartDay: DateTime.monday,
        now: now,
      );
      expect(thisWeek.map((e) => e.id).toList(), [1, 2]);

      final thisMonth = SessionFilterService.apply(
        sessions,
        const SessionFilter(dateRange: DateRangeFilter.thisMonth),
        now: now,
      );
      expect(thisMonth.map((e) => e.id).toList(), [1, 2, 3]);
    });

    test('combines skillId, query, and dateRange filters', () {
      final result = SessionFilterService.apply(
        sessions,
        const SessionFilter(
          skillId: 1,
          query: 'chord',
          dateRange: DateRangeFilter.thisMonth,
        ),
        now: now,
      );
      expect(result.map((e) => e.id).toList(), [3]);
    });

    test('respects weekStartDay for thisWeek and trims whitespace query', () {
      final sunWeek = SessionFilterService.apply(
        sessions,
        const SessionFilter(
          query: '   ',
          dateRange: DateRangeFilter.thisWeek,
        ),
        weekStartDay: DateTime.sunday,
        now: now,
      );
      expect(sunWeek.map((e) => e.id).toList(), [1, 2]);
    });

    test('breaks identical timestamp ties by id descending and returns empty on miss', () {
      final sameTime = DateTime(2026, 12, 8, 12, 0);
      final tied = [
        _session(5, 1, sameTime, notes: 'alpha'),
        _session(9, 1, sameTime, notes: 'beta'),
      ];
      final sorted = SessionFilterService.apply(
        tied,
        const SessionFilter(),
        now: now,
      );
      expect(sorted.map((e) => e.id).toList(), [9, 5]);

      final empty = SessionFilterService.apply(
        tied,
        const SessionFilter(query: 'nonexistent'),
        now: now,
      );
      expect(empty, isEmpty);
    });
  });
}
