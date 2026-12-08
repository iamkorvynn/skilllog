import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/date_utils.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/models/skill.dart';
import 'package:skilllog/services/goal_calculator.dart';

PracticeSession _sessionAt(DateTime local, int skillId, int minutes) {
  final ms = SkillDateUtils.toUtcMillis(local);
  return PracticeSession(
    skillId: skillId,
    practicedAtMs: ms,
    durationMinutes: minutes,
    rating: 4,
    createdAtMs: ms,
  );
}

Skill _skill(int id, {int daily = 30, int weekly = 150}) {
  return Skill(
    id: id,
    name: 'Skill $id',
    category: 'Coding',
    colorValue: 0xFF14B8A6,
    iconKey: 'code',
    dailyTargetMinutes: daily,
    weeklyTargetMinutes: weekly,
    createdAtMs: 1700000000000,
    updatedAtMs: 1700000000000,
  );
}

void main() {
  // Tuesday 8 Dec 2026
  final now = DateTime(2026, 12, 8, 16, 0);

  group('GoalCalculator', () {
    test('minutesTodayForSkill sums only sessions on today local calendar day', () {
      final sessions = [
        _sessionAt(DateTime(2026, 12, 8, 9, 0), 1, 20),
        _sessionAt(DateTime(2026, 12, 8, 21, 0), 1, 15),
        _sessionAt(DateTime(2026, 12, 7, 23, 30), 1, 40),
        _sessionAt(DateTime(2026, 12, 8, 10, 0), 2, 50),
      ];
      expect(GoalCalculator.minutesTodayForSkill(1, sessions, now: now), 35);
      expect(GoalCalculator.minutesTodayForSkill(2, sessions, now: now), 50);
    });

    test('minutesThisWeekForSkill respects weekStartDay', () {
      final sessions = [
        // Sunday 6 Dec 2026
        _sessionAt(DateTime(2026, 12, 6, 14, 0), 1, 25),
        // Monday 7 Dec 2026
        _sessionAt(DateTime(2026, 12, 7, 14, 0), 1, 30),
        // Tuesday 8 Dec 2026
        _sessionAt(DateTime(2026, 12, 8, 14, 0), 1, 20),
      ];

      // Monday week start: Dec 7 + Dec 8 = 50m
      expect(
        GoalCalculator.minutesThisWeekForSkill(
          1,
          sessions,
          weekStartDay: DateTime.monday,
          now: now,
        ),
        50,
      );

      // Sunday week start: Dec 6 + Dec 7 + Dec 8 = 75m
      expect(
        GoalCalculator.minutesThisWeekForSkill(
          1,
          sessions,
          weekStartDay: DateTime.sunday,
          now: now,
        ),
        75,
      );
    });

    test('countDailyTargetsHit counts skills meeting positive daily targets', () {
      final skills = [
        _skill(1, daily: 30),
        _skill(2, daily: 45),
        _skill(3, daily: 0), // No daily target set
      ];
      final sessions = [
        _sessionAt(DateTime(2026, 12, 8, 9, 0), 1, 30), // Exact hit
        _sessionAt(DateTime(2026, 12, 8, 10, 0), 2, 20), // Below 45
        _sessionAt(DateTime(2026, 12, 8, 11, 0), 3, 60), // Ignored (target 0)
      ];

      final counts = GoalCalculator.countDailyTargetsHit(
        skills,
        sessions,
        now: now,
      );
      expect(counts.hit, 1);
      expect(counts.totalWithTarget, 2);
    });

    test('hasSessionToday returns true only when skill has a session today', () {
      final sessions = [_sessionAt(DateTime(2026, 12, 7, 20, 0), 1, 15)];
      expect(GoalCalculator.hasSessionToday(1, sessions, now: now), isFalse);
      final withToday = [
        ...sessions,
        _sessionAt(DateTime(2026, 12, 8, 8, 0), 1, 10),
      ];
      expect(GoalCalculator.hasSessionToday(1, withToday, now: now), isTrue);
    });

    test('countDailyTargetsHit ignores skills without persisted id and handles empty', () {
      final unsaved = Skill(
        name: 'Unsaved',
        category: 'Other',
        colorValue: 0xFFF59E0B,
        iconKey: 'star',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
        createdAtMs: 1,
        updatedAtMs: 1,
      );
      final counts = GoalCalculator.countDailyTargetsHit(
        [unsaved],
        const [],
        now: now,
      );
      expect(counts.hit, 0);
      expect(counts.totalWithTarget, 0);
    });

    test('minutesThisWeekForSkill excludes sessions from prior or next week', () {
      final sessions = [
        _sessionAt(DateTime(2026, 12, 6, 23, 59), 1, 50), // Sunday before Mon Dec 7
        _sessionAt(DateTime(2026, 12, 7, 0, 0), 1, 25), // Monday Dec 7 start
        _sessionAt(DateTime(2026, 12, 14, 0, 0), 1, 40), // Next Monday exclusive
      ];
      expect(
        GoalCalculator.minutesThisWeekForSkill(
          1,
          sessions,
          weekStartDay: DateTime.monday,
          now: now,
        ),
        25,
      );
    });
  });
}
