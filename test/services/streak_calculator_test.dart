import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/date_utils.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/services/streak_calculator.dart';

PracticeSession _sessionAt(DateTime localTime, {int skillId = 1, int minutes = 20, int? id}) {
  final ms = SkillDateUtils.toUtcMillis(localTime);
  return PracticeSession(
    id: id,
    skillId: skillId,
    practicedAtMs: ms,
    durationMinutes: minutes,
    rating: 4,
    createdAtMs: ms,
  );
}

void main() {
  final now = DateTime(2026, 12, 8, 15, 0);

  group('StreakCalculator.computeCurrentStreak', () {
    test('returns 0 for empty sessions', () {
      expect(StreakCalculator.computeCurrentStreak(const [], now: now), 0);
    });

    test('returns 1 when practiced today only', () {
      final sessions = [_sessionAt(DateTime(2026, 12, 8, 9, 0))];
      expect(StreakCalculator.computeCurrentStreak(sessions, now: now), 1);
    });

    test('returns 1 when practiced yesterday only (today still pending)', () {
      final sessions = [_sessionAt(DateTime(2026, 12, 7, 21, 30))];
      expect(StreakCalculator.computeCurrentStreak(sessions, now: now), 1);
    });

    test('returns 0 when most recent session was 2 days ago (gap breaks streak)', () {
      final sessions = [_sessionAt(DateTime(2026, 12, 6, 21, 30))];
      expect(StreakCalculator.computeCurrentStreak(sessions, now: now), 0);
    });

    test('counts multiple sessions on same day as a single streak day', () {
      final sessions = [
        _sessionAt(DateTime(2026, 12, 8, 8, 0)),
        _sessionAt(DateTime(2026, 12, 8, 20, 0)),
        _sessionAt(DateTime(2026, 12, 7, 18, 0)),
      ];
      expect(StreakCalculator.computeCurrentStreak(sessions, now: now), 2);
    });

    test('stops at gap day in history', () {
      final sessions = [
        _sessionAt(DateTime(2026, 12, 8, 10, 0)),
        _sessionAt(DateTime(2026, 12, 7, 10, 0)),
        // Dec 6 missed!
        _sessionAt(DateTime(2026, 12, 5, 10, 0)),
        _sessionAt(DateTime(2026, 12, 4, 10, 0)),
      ];
      expect(StreakCalculator.computeCurrentStreak(sessions, now: now), 2);
    });

    test('handles unsorted session input order and year rollover streaks', () {
      final jan2 = DateTime(2026, 1, 2, 12, 0);
      final sessions = [
        _sessionAt(DateTime(2025, 12, 31, 22, 0)),
        _sessionAt(DateTime(2026, 1, 2, 8, 0)),
        _sessionAt(DateTime(2026, 1, 1, 15, 0)),
        _sessionAt(DateTime(2025, 12, 30, 9, 0)),
      ];
      expect(StreakCalculator.computeCurrentStreak(sessions, now: jan2), 4);
    });

    test('extractPracticeDays deduplicates and sorts ascending', () {
      final sessions = [
        _sessionAt(DateTime(2026, 12, 8, 20, 0)),
        _sessionAt(DateTime(2026, 12, 6, 8, 0)),
        _sessionAt(DateTime(2026, 12, 8, 7, 0)),
      ];
      expect(
        StreakCalculator.extractPracticeDays(sessions),
        [DateTime(2026, 12, 6), DateTime(2026, 12, 8)],
      );
    });
  });
}
