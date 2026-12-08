import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/date_utils.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/models/session_filter.dart';
import 'package:skilllog/services/session_filter_service.dart';

PracticeSession _s(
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
    durationMinutes: 20,
    notes: notes,
    rating: 4,
    createdAtMs: ms,
  );
}

void main() {
  final now = DateTime(2026, 12, 8, 15, 0);

  group('SessionFilterService edge cases', () {
    test('today range includes 00:00:00 and excludes 23:59:59 yesterday', () {
      final sessions = [
        _s(1, 1, DateTime(2026, 12, 7, 23, 59, 59)),
        _s(2, 1, DateTime(2026, 12, 8, 0, 0, 0)),
        _s(3, 1, DateTime(2026, 12, 8, 23, 59, 59)),
        _s(4, 1, DateTime(2026, 12, 9, 0, 0, 0)),
      ];
      final res = SessionFilterService.apply(
        sessions,
        const SessionFilter(dateRange: DateRangeFilter.today),
        now: now,
      );
      expect(res.map((e) => e.id).toList(), [3, 2]);
    });

    test('thisMonth range includes 1st of month and excludes prior month end', () {
      final sessions = [
        _s(1, 1, DateTime(2026, 11, 30, 23, 59)),
        _s(2, 1, DateTime(2026, 12, 1, 0, 0)),
        _s(3, 1, DateTime(2026, 12, 31, 23, 59)),
        _s(4, 1, DateTime(2027, 1, 1, 0, 0)),
      ];
      final res = SessionFilterService.apply(
        sessions,
        const SessionFilter(dateRange: DateRangeFilter.thisMonth),
        now: now,
      );
      expect(res.map((e) => e.id).toList(), [3, 2]);
    });

    test('thisMonth handles leap year February 29 properly', () {
      final febNow = DateTime(2024, 2, 20, 12, 0);
      final sessions = [
        _s(1, 1, DateTime(2024, 2, 29, 23, 0)),
        _s(2, 1, DateTime(2024, 3, 1, 0, 0)),
      ];
      final res = SessionFilterService.apply(
        sessions,
        const SessionFilter(dateRange: DateRangeFilter.thisMonth),
        now: febNow,
      );
      expect(res.map((e) => e.id).toList(), [1]);
    });

    test('thisWeek respects all 7 weekStartDay configurations', () {
      // Tuesday Dec 8 -> Sunday Dec 6 falls in thisWeek when the week starts Wed..Sun (3..7),
      // and in the prior week when the week starts Mon (1) or Tue (2).
      final sessions = [_s(1, 1, DateTime(2026, 12, 6, 12, 0))];
      for (var start = DateTime.monday; start <= DateTime.sunday; start++) {
        final res = SessionFilterService.apply(
          sessions,
          const SessionFilter(dateRange: DateRangeFilter.thisWeek),
          weekStartDay: start,
          now: now,
        );
        final expectedCount =
            (start == DateTime.monday || start == DateTime.tuesday) ? 0 : 1;
        expect(res.length, expectedCount);
      }
    });

    test('query search trims leading and trailing spaces', () {
      final sessions = [
        _s(1, 1, now, notes: 'Pentatonic scale'),
        _s(2, 1, now, notes: 'Chord voicings'),
      ];
      final res = SessionFilterService.apply(
        sessions,
        const SessionFilter(query: '  SCALE  '),
        now: now,
      );
      expect(res.map((e) => e.id).toList(), [1]);
    });

    test('query search matches partial substring inside notes', () {
      final sessions = [_s(1, 1, now, notes: 'Practiced fingerpicking patterns')];
      final res = SessionFilterService.apply(
        sessions,
        const SessionFilter(query: 'pick'),
        now: now,
      );
      expect(res.length, 1);
    });

    test('query search handles empty notes safely without crash', () {
      final sessions = [_s(1, 1, now, notes: '')];
      final res = SessionFilterService.apply(
        sessions,
        const SessionFilter(query: 'jazz'),
        now: now,
      );
      expect(res, isEmpty);
    });

    test('handles sessions with null id during tie-breaking sort', () {
      final sessions = [
        _s(2, 1, now),
        PracticeSession(
          skillId: 1,
          practicedAtMs: SkillDateUtils.toUtcMillis(now),
          durationMinutes: 10,
          rating: 4,
          createdAtMs: 1,
        ),
      ];
      final res = SessionFilterService.apply(sessions, const SessionFilter(), now: now);
      expect(res.length, 2);
      expect(res.first.id, 2);
    });

    test('skillId filter returns empty when no sessions belong to skillId', () {
      final sessions = [_s(1, 1, now)];
      final res = SessionFilterService.apply(
        sessions,
        const SessionFilter(skillId: 42),
        now: now,
      );
      expect(res, isEmpty);
    });

    test('all range includes very old historical sessions', () {
      final sessions = [
        _s(1, 1, DateTime(2018, 1, 1, 10, 0)),
        _s(2, 1, DateTime(2026, 12, 8, 10, 0)),
      ];
      final res = SessionFilterService.apply(
        sessions,
        const SessionFilter(dateRange: DateRangeFilter.all),
        now: now,
      );
      expect(res.map((e) => e.id).toList(), [2, 1]);
    });

    test('combines skillId and today range cleanly', () {
      final sessions = [
        _s(1, 1, DateTime(2026, 12, 8, 9, 0)),
        _s(2, 2, DateTime(2026, 12, 8, 10, 0)),
        _s(3, 1, DateTime(2026, 12, 7, 10, 0)),
      ];
      final res = SessionFilterService.apply(
        sessions,
        const SessionFilter(skillId: 1, dateRange: DateRangeFilter.today),
        now: now,
      );
      expect(res.map((e) => e.id).toList(), [1]);
    });

    test('empty input list always returns empty list', () {
      for (final range in DateRangeFilter.values) {
        final res = SessionFilterService.apply(
          const [],
          SessionFilter(query: 'abc', skillId: 1, dateRange: range),
          now: now,
        );
        expect(res, isEmpty);
      }
    });

    test('sorts strictly by practicedAtMs descending regardless of input order', () {
      final sessions = [
        _s(1, 1, DateTime(2026, 12, 1, 10, 0)),
        _s(2, 1, DateTime(2026, 12, 8, 10, 0)),
        _s(3, 1, DateTime(2026, 12, 4, 10, 0)),
      ];
      final res = SessionFilterService.apply(sessions, const SessionFilter(), now: now);
      expect(res.map((e) => e.id).toList(), [2, 3, 1]);
    });

    test('unicode note search works case-insensitively', () {
      final sessions = [_s(1, 1, now, notes: 'Español conversation')];
      final res = SessionFilterService.apply(
        sessions,
        const SessionFilter(query: 'español'),
        now: now,
      );
      expect(res.length, 1);
    });

    test('does not mutate input list passed to apply', () {
      final original = [
        _s(1, 1, DateTime(2026, 12, 1)),
        _s(2, 1, DateTime(2026, 12, 8)),
      ];
      SessionFilterService.apply(original, const SessionFilter(), now: now);
      expect(original.first.id, 1);
    });
  });
}
