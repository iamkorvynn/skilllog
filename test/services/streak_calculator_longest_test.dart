import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/date_utils.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/models/skill.dart';
import 'package:skilllog/models/stats_models.dart';
import 'package:skilllog/services/streak_calculator.dart';

PracticeSession _sessionAt(DateTime localTime, {int skillId = 1, int? id}) {
  final ms = SkillDateUtils.toUtcMillis(localTime);
  return PracticeSession(
    id: id,
    skillId: skillId,
    practicedAtMs: ms,
    durationMinutes: 25,
    rating: 4,
    createdAtMs: ms,
  );
}

Skill _skill(int id, String name) {
  return Skill(
    id: id,
    name: name,
    category: 'Music',
    colorValue: 0xFFF59E0B,
    iconKey: 'music_note',
    dailyTargetMinutes: 30,
    weeklyTargetMinutes: 150,
    createdAtMs: 1700000000000,
    updatedAtMs: 1700000000000,
  );
}

void main() {
  final now = DateTime(2026, 12, 8, 12, 0);

  group('StreakCalculator longest & overall streaks', () {
    test('computeLongestStreak finds historical max run even when current is 0', () {
      final sessions = [
        _sessionAt(DateTime(2026, 11, 1, 9, 0)),
        _sessionAt(DateTime(2026, 11, 2, 9, 0)),
        _sessionAt(DateTime(2026, 11, 3, 9, 0)),
        _sessionAt(DateTime(2026, 11, 4, 9, 0)),
        // Gap, then a 2-day run ending Dec 1
        _sessionAt(DateTime(2026, 11, 30, 9, 0)),
        _sessionAt(DateTime(2026, 12, 1, 9, 0)),
      ];
      expect(StreakCalculator.computeLongestStreak(sessions), 4);
      expect(StreakCalculator.computeCurrentStreak(sessions, now: now), 0);
    });

    test('deleting middle session recomputes and splits longest streak', () {
      final s1 = _sessionAt(DateTime(2026, 12, 5, 9, 0), id: 1);
      final s2 = _sessionAt(DateTime(2026, 12, 6, 9, 0), id: 2);
      final s3 = _sessionAt(DateTime(2026, 12, 7, 9, 0), id: 3);
      final s4 = _sessionAt(DateTime(2026, 12, 8, 9, 0), id: 4);

      final beforeDelete = [s1, s2, s3, s4];
      expect(
        StreakCalculator.computeStreaksForSkill(1, beforeDelete, now: now),
        const StreakInfo(currentStreak: 4, longestStreak: 4),
      );

      final afterDelete = [s1, s3, s4];
      expect(
        StreakCalculator.computeStreaksForSkill(1, afterDelete, now: now),
        const StreakInfo(currentStreak: 2, longestStreak: 2),
      );
    });

    test('computeOverallLongestStreak finds best streak across all skills', () {
      final skills = [_skill(1, 'Guitar'), _skill(2, 'Coding')];
      final sessions = [
        // Skill 1: 2-day streak
        _sessionAt(DateTime(2026, 12, 7, 9, 0), skillId: 1),
        _sessionAt(DateTime(2026, 12, 8, 9, 0), skillId: 1),
        // Skill 2: 3-day historical streak
        _sessionAt(DateTime(2026, 11, 10, 9, 0), skillId: 2),
        _sessionAt(DateTime(2026, 11, 11, 9, 0), skillId: 2),
        _sessionAt(DateTime(2026, 11, 12, 9, 0), skillId: 2),
      ];
      expect(StreakCalculator.computeOverallLongestStreak(skills, sessions), 3);
    });

    test('computeOverallLongestStreak returns 0 with no skills or sessions', () {
      expect(StreakCalculator.computeOverallLongestStreak(const [], const []), 0);
      expect(
        StreakCalculator.computeOverallLongestStreak([_skill(1, 'Guitar')], const []),
        0,
      );
    });

    test('computeStreaksForSkill isolates sessions to the requested skillId', () {
      final sessions = [
        _sessionAt(DateTime(2026, 12, 8, 9, 0), skillId: 1),
        _sessionAt(DateTime(2026, 12, 7, 9, 0), skillId: 2),
        _sessionAt(DateTime(2026, 12, 6, 9, 0), skillId: 2),
      ];
      expect(
        StreakCalculator.computeStreaksForSkill(1, sessions, now: now),
        const StreakInfo(currentStreak: 1, longestStreak: 1),
      );
      expect(
        StreakCalculator.computeStreaksForSkill(2, sessions, now: now),
        const StreakInfo(currentStreak: 2, longestStreak: 2),
      );
      expect(
        StreakCalculator.computeStreaksForSkill(99, sessions, now: now),
        StreakInfo.zero,
      );
    });

    test('computeLongestStreak handles 30-day unbroken streak across month change', () {
      final start = DateTime(2026, 11, 10, 9, 0);
      final sessions = List<PracticeSession>.generate(
        30,
        (i) => _sessionAt(start.add(Duration(days: i)), skillId: 1, id: i + 1),
      );
      expect(StreakCalculator.computeLongestStreak(sessions), 30);
    });
  });
}
