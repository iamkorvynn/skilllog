import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/date_utils.dart';

void main() {
  group('SkillDateUtils local calendar day helpers', () {
    test('toUtcMillis and toLocalFromUtcMillis round-trip exact instant', () {
      final now = DateTime(2026, 12, 8, 14, 35, 22);
      final millis = SkillDateUtils.toUtcMillis(now);
      final restored = SkillDateUtils.toLocalFromUtcMillis(millis);
      expect(restored.millisecondsSinceEpoch, now.millisecondsSinceEpoch);
      expect(restored.isUtc, isFalse);
    });

    test('startOfLocalDay strips hours, minutes, seconds, millis', () {
      final dt = DateTime(2026, 12, 8, 23, 59, 59, 999);
      expect(SkillDateUtils.startOfLocalDay(dt), DateTime(2026, 12, 8));
    });

    test('localDayKey formats YYYY-MM-DD with zero padding', () {
      expect(SkillDateUtils.localDayKey(DateTime(2026, 1, 5)), '2026-01-05');
      expect(SkillDateUtils.localDayKey(DateTime(2026, 12, 8)), '2026-12-08');
    });

    test('isSameLocalDay compares calendar date ignoring time of day', () {
      final morning = DateTime(2026, 12, 8, 6, 0);
      final night = DateTime(2026, 12, 8, 23, 59);
      final nextDay = DateTime(2026, 12, 9, 0, 1);
      expect(SkillDateUtils.isSameLocalDay(morning, night), isTrue);
      expect(SkillDateUtils.isSameLocalDay(morning, nextDay), isFalse);
    });

    test('addLocalDays handles month and year rollovers', () {
      expect(
        SkillDateUtils.addLocalDays(DateTime(2026, 12, 31, 18, 0), 1),
        DateTime(2027, 1, 1),
      );
      expect(
        SkillDateUtils.addLocalDays(DateTime(2026, 3, 1), -1),
        DateTime(2026, 2, 28),
      );
    });

    test('daysBetweenLocalDates returns signed calendar day difference', () {
      final a = DateTime(2026, 12, 5, 22, 0);
      final b = DateTime(2026, 12, 8, 1, 0);
      expect(SkillDateUtils.daysBetweenLocalDates(a, b), 3);
      expect(SkillDateUtils.daysBetweenLocalDates(b, a), -3);
      expect(SkillDateUtils.daysBetweenLocalDates(a, a), 0);
    });

    test('localDayFromUtcMillis converts UTC timestamp to local calendar day', () {
      final localSample = DateTime(2026, 12, 8, 12, 30);
      final ms = SkillDateUtils.toUtcMillis(localSample);
      expect(SkillDateUtils.localDayFromUtcMillis(ms), DateTime(2026, 12, 8));
    });

    test('addLocalDays handles leap year February 29 properly', () {
      expect(
        SkillDateUtils.addLocalDays(DateTime(2024, 2, 28, 23, 0), 1),
        DateTime(2024, 2, 29),
      );
      expect(
        SkillDateUtils.addLocalDays(DateTime(2024, 2, 29), 1),
        DateTime(2024, 3, 1),
      );
    });

    test('daysBetweenLocalDates handles year boundaries and multi-month spans', () {
      expect(
        SkillDateUtils.daysBetweenLocalDates(
          DateTime(2025, 12, 30, 23, 59),
          DateTime(2026, 1, 2, 0, 1),
        ),
        3,
      );
      expect(
        SkillDateUtils.daysBetweenLocalDates(
          DateTime(2024, 2, 28),
          DateTime(2024, 3, 1),
        ),
        2,
      );
    });

    test('isSameLocalDay distinguishes 23:59:59.999 from next day 00:00:00.000', () {
      final end = DateTime(2026, 12, 8, 23, 59, 59, 999);
      final next = DateTime(2026, 12, 9, 0, 0, 0, 0);
      expect(SkillDateUtils.isSameLocalDay(end, next), isFalse);
      expect(SkillDateUtils.localDayKey(end), '2026-12-08');
      expect(SkillDateUtils.localDayKey(next), '2026-12-09');
    });
  });
}
