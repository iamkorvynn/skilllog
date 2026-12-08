import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/date_utils.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/services/stats_calculator.dart';

PracticeSession _session(DateTime dt, int minutes) {
  final ms = SkillDateUtils.toUtcMillis(dt);
  return PracticeSession(
    skillId: 1,
    practicedAtMs: ms,
    durationMinutes: minutes,
    rating: 4,
    createdAtMs: ms,
  );
}

void main() {
  // Tuesday 8 Dec 2026 -> Monday week start is 7 Dec 2026.
  final now = DateTime(2026, 12, 8, 12, 0);

  group('StatsCalculator weekly and monthly periods', () {
    test('computeWeeklyMinutesLast8Weeks returns exactly 8 buckets ending current week', () {
      final sessions = [
        _session(DateTime(2026, 12, 8, 10, 0), 45), // Current week (Dec 7)
        _session(DateTime(2026, 12, 1, 10, 0), 30), // Previous week (Nov 30)
        _session(DateTime(2026, 10, 19, 10, 0), 60), // 7 weeks before current (Oct 19)
        _session(DateTime(2026, 10, 1, 10, 0), 99), // Outside 8-week window
      ];

      final weeks = StatsCalculator.computeWeeklyMinutesLast8Weeks(
        sessions,
        weekStartDay: DateTime.monday,
        now: now,
      );

      expect(weeks.length, 8);
      expect(weeks.first.weekStartLocal, DateTime(2026, 10, 19));
      expect(weeks.first.totalMinutes, 60);
      expect(weeks[6].weekStartLocal, DateTime(2026, 11, 30));
      expect(weeks[6].totalMinutes, 30);
      expect(weeks.last.weekStartLocal, DateTime(2026, 12, 7));
      expect(weeks.last.totalMinutes, 45);
    });

    test('computeMonthlyTotals aggregates across months sorted newest first', () {
      final sessions = [
        _session(DateTime(2025, 12, 15, 10, 0), 50),
        _session(DateTime(2026, 11, 10, 10, 0), 20),
        _session(DateTime(2026, 11, 20, 10, 0), 35),
        _session(DateTime(2026, 12, 8, 10, 0), 40),
      ];

      final months = StatsCalculator.computeMonthlyTotals(sessions);
      expect(months.length, 3);
      expect(months[0].year, 2026);
      expect(months[0].month, 12);
      expect(months[0].totalMinutes, 40);
      expect(months[1].year, 2026);
      expect(months[1].month, 11);
      expect(months[1].totalMinutes, 55);
      expect(months[1].sessionCount, 2);
      expect(months[2].year, 2025);
      expect(months[2].month, 12);
      expect(months[2].totalMinutes, 50);
    });

    test('computeWeeklyMinutesLast8Weeks respects Sunday week start', () {
      final sessions = [
        _session(DateTime(2026, 12, 6, 15, 0), 40), // Sunday Dec 6
        _session(DateTime(2026, 12, 7, 15, 0), 20), // Monday Dec 7
      ];
      final weeks = StatsCalculator.computeWeeklyMinutesLast8Weeks(
        sessions,
        weekStartDay: DateTime.sunday,
        now: now,
      );
      expect(weeks.last.weekStartLocal, DateTime(2026, 12, 6));
      expect(weeks.last.totalMinutes, 60);
      expect(weeks.last.sessionCount, 2);
    });

    test('computeWeeklyMinutesLast8Weeks returns 8 zeroed weeks for empty sessions', () {
      final weeks = StatsCalculator.computeWeeklyMinutesLast8Weeks(
        const [],
        now: now,
      );
      expect(weeks.length, 8);
      expect(weeks.every((w) => w.totalMinutes == 0 && w.sessionCount == 0), isTrue);
      expect(StatsCalculator.computeMonthlyTotals(const []), isEmpty);
    });
  });
}
