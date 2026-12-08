import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/date_utils.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/models/skill.dart';
import 'package:skilllog/models/stats_models.dart';
import 'package:skilllog/services/streak_calculator.dart';

PracticeSession _s(DateTime dt, {int skillId = 1, int minutes = 20, int? id}) {
  final ms = SkillDateUtils.toUtcMillis(dt);
  return PracticeSession(
    id: id,
    skillId: skillId,
    practicedAtMs: ms,
    durationMinutes: minutes,
    rating: 4,
    createdAtMs: ms,
  );
}

Skill _skill(int id) => Skill(
  id: id,
  name: 'Skill $id',
  category: 'Other',
  colorValue: 0xFFF59E0B,
  iconKey: 'star',
  dailyTargetMinutes: 30,
  weeklyTargetMinutes: 150,
  createdAtMs: 1,
  updatedAtMs: 1,
);

void main() {
  group('StreakCalculator edge cases', () {
    test('leap day Feb 28 -> Feb 29 -> Mar 1 forms unbroken 3-day streak', () {
      final now = DateTime(2024, 3, 1, 12, 0);
      final sessions = [
        _s(DateTime(2024, 2, 28, 22, 0)),
        _s(DateTime(2024, 2, 29, 10, 0)),
        _s(DateTime(2024, 3, 1, 9, 0)),
      ];
      expect(StreakCalculator.computeCurrentStreak(sessions, now: now), 3);
      expect(StreakCalculator.computeLongestStreak(sessions), 3);
    });

    test('non-leap Feb 28 -> Mar 1 forms unbroken 2-day streak', () {
      final now = DateTime(2026, 3, 1, 12, 0);
      final sessions = [
        _s(DateTime(2026, 2, 28, 10, 0)),
        _s(DateTime(2026, 3, 1, 10, 0)),
      ];
      expect(StreakCalculator.computeCurrentStreak(sessions, now: now), 2);
    });

    test('100-day continuous streak computes current and longest as 100', () {
      final start = DateTime(2026, 8, 31, 9, 0);
      final sessions = List<PracticeSession>.generate(
        100,
        (i) => _s(start.add(Duration(days: i)), id: i + 1),
      );
      final now = DateTime(2026, 12, 8, 12, 0);
      expect(StreakCalculator.computeCurrentStreak(sessions, now: now), 100);
      expect(StreakCalculator.computeLongestStreak(sessions), 100);
    });

    test('sessions at 23:59 yesterday and 00:01 today count as 2-day streak', () {
      final now = DateTime(2026, 12, 8, 12, 0);
      final sessions = [
        _s(DateTime(2026, 12, 7, 23, 59)),
        _s(DateTime(2026, 12, 8, 0, 1)),
      ];
      expect(StreakCalculator.computeCurrentStreak(sessions, now: now), 2);
    });

    test('multiple sessions yesterday with none today yields streak of 1', () {
      final now = DateTime(2026, 12, 8, 23, 0);
      final sessions = [
        _s(DateTime(2026, 12, 7, 8, 0)),
        _s(DateTime(2026, 12, 7, 20, 0)),
      ];
      expect(StreakCalculator.computeCurrentStreak(sessions, now: now), 1);
    });

    test('gap of 1 day between yesterday and 3 days ago yields current 1, longest 2', () {
      final now = DateTime(2026, 12, 8, 12, 0);
      final sessions = [
        _s(DateTime(2026, 12, 4, 9, 0)),
        _s(DateTime(2026, 12, 5, 9, 0)),
        // Dec 6 missed
        _s(DateTime(2026, 12, 7, 9, 0)),
      ];
      expect(StreakCalculator.computeCurrentStreak(sessions, now: now), 1);
      expect(StreakCalculator.computeLongestStreak(sessions), 2);
    });

    test('deleting today session falls back current streak to yesterday run', () {
      final now = DateTime(2026, 12, 8, 12, 0);
      final d6 = _s(DateTime(2026, 12, 6, 9, 0), id: 1);
      final d7 = _s(DateTime(2026, 12, 7, 9, 0), id: 2);
      final d8 = _s(DateTime(2026, 12, 8, 9, 0), id: 3);

      expect(
        StreakCalculator.computeStreaksForSkill(1, [d6, d7, d8], now: now),
        const StreakInfo(currentStreak: 3, longestStreak: 3),
      );
      expect(
        StreakCalculator.computeStreaksForSkill(1, [d6, d7], now: now),
        const StreakInfo(currentStreak: 2, longestStreak: 2),
      );
    });

    test('deleting earliest session shrinks both current and longest streak', () {
      final now = DateTime(2026, 12, 8, 12, 0);
      final d6 = _s(DateTime(2026, 12, 6, 9, 0), id: 1);
      final d7 = _s(DateTime(2026, 12, 7, 9, 0), id: 2);
      final d8 = _s(DateTime(2026, 12, 8, 9, 0), id: 3);

      expect(
        StreakCalculator.computeStreaksForSkill(1, [d7, d8], now: now),
        const StreakInfo(currentStreak: 2, longestStreak: 2),
      );
      expect(
        StreakCalculator.computeStreaksForSkill(1, [d6, d7, d8], now: now).longestStreak,
        3,
      );
    });

    test('computeLongestStreak returns 0 for empty list and 1 for single session', () {
      expect(StreakCalculator.computeLongestStreak(const []), 0);
      expect(StreakCalculator.computeLongestStreak([_s(DateTime(2026, 12, 8))]), 1);
    });

    test('computeLongestStreak picks later longer run over earlier shorter run', () {
      final sessions = [
        _s(DateTime(2026, 11, 1)),
        _s(DateTime(2026, 11, 2)),
        // gap
        _s(DateTime(2026, 12, 1)),
        _s(DateTime(2026, 12, 2)),
        _s(DateTime(2026, 12, 3)),
        _s(DateTime(2026, 12, 4)),
      ];
      expect(StreakCalculator.computeLongestStreak(sessions), 4);
    });

    test('computeOverallLongestStreak skips skills with null id', () {
      const unsaved = Skill(
        name: 'Draft',
        category: 'Other',
        colorValue: 0xFFF59E0B,
        iconKey: 'star',
        dailyTargetMinutes: 10,
        weeklyTargetMinutes: 50,
        createdAtMs: 1,
        updatedAtMs: 1,
      );
      expect(
        StreakCalculator.computeOverallLongestStreak([unsaved], [_s(DateTime(2026, 12, 8))]),
        0,
      );
    });

    test('computeOverallLongestStreak chooses maximum across 3 skills', () {
      final skills = [_skill(1), _skill(2), _skill(3)];
      final sessions = [
        _s(DateTime(2026, 12, 8), skillId: 1),
        _s(DateTime(2026, 12, 6), skillId: 2),
        _s(DateTime(2026, 12, 7), skillId: 2),
        _s(DateTime(2026, 12, 8), skillId: 2),
        _s(DateTime(2026, 10, 1), skillId: 3),
        _s(DateTime(2026, 10, 2), skillId: 3),
        _s(DateTime(2026, 10, 3), skillId: 3),
        _s(DateTime(2026, 10, 4), skillId: 3),
        _s(DateTime(2026, 10, 5), skillId: 3),
      ];
      expect(StreakCalculator.computeOverallLongestStreak(skills, sessions), 5);
    });

    test('extractPracticeDays returns empty list for empty sessions', () {
      expect(StreakCalculator.extractPracticeDays(const []), isEmpty);
    });

    test('sessions two days ago and four days ago yield current streak 0', () {
      final now = DateTime(2026, 12, 8, 12, 0);
      final sessions = [
        _s(DateTime(2026, 12, 4)),
        _s(DateTime(2026, 12, 6)),
      ];
      expect(StreakCalculator.computeCurrentStreak(sessions, now: now), 0);
    });

    test('duplicate sessions across multiple days still count each day once', () {
      final now = DateTime(2026, 12, 8, 12, 0);
      final sessions = [
        _s(DateTime(2026, 12, 6, 8, 0)),
        _s(DateTime(2026, 12, 6, 18, 0)),
        _s(DateTime(2026, 12, 7, 9, 0)),
        _s(DateTime(2026, 12, 7, 21, 0)),
        _s(DateTime(2026, 12, 8, 7, 0)),
      ];
      expect(StreakCalculator.computeCurrentStreak(sessions, now: now), 3);
      expect(StreakCalculator.computeLongestStreak(sessions), 3);
    });
  });
}
