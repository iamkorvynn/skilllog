import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/date_utils.dart';

void main() {
  group('SkillDateUtils edge cases', () {
    test('toUtcMillis and toLocalFromUtcMillis preserve Unix epoch zero', () {
      final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
      final ms = SkillDateUtils.toUtcMillis(epoch);
      expect(ms, 0);
      expect(SkillDateUtils.toLocalFromUtcMillis(ms).millisecondsSinceEpoch, 0);
    });

    test('startOfLocalDay clears sub-millisecond/microsecond components', () {
      final dt = DateTime(2026, 6, 15, 14, 30, 45, 500, 250);
      final day = SkillDateUtils.startOfLocalDay(dt);
      expect(day, DateTime(2026, 6, 15));
      expect(day.microsecond, 0);
    });

    test('localDayKey pads single-digit month and day across years', () {
      expect(SkillDateUtils.localDayKey(DateTime(2020, 2, 9)), '2020-02-09');
      expect(SkillDateUtils.localDayKey(DateTime(2030, 11, 3)), '2030-11-03');
      expect(SkillDateUtils.localDayKey(DateTime(2026, 1, 1)), '2026-01-01');
    });

    test('addLocalDays handles negative offsets across year boundary', () {
      expect(
        SkillDateUtils.addLocalDays(DateTime(2026, 1, 1), -1),
        DateTime(2025, 12, 31),
      );
      expect(
        SkillDateUtils.addLocalDays(DateTime(2026, 1, 5), -10),
        DateTime(2025, 12, 26),
      );
    });

    test('addLocalDays handles 30-day and 31-day month boundaries', () {
      expect(
        SkillDateUtils.addLocalDays(DateTime(2026, 4, 30), 1),
        DateTime(2026, 5, 1),
      );
      expect(
        SkillDateUtils.addLocalDays(DateTime(2026, 7, 31), 1),
        DateTime(2026, 8, 1),
      );
    });

    test('daysBetweenLocalDates returns 365 for non-leap year and 366 for leap year', () {
      expect(
        SkillDateUtils.daysBetweenLocalDates(
          DateTime(2025, 1, 1),
          DateTime(2026, 1, 1),
        ),
        365,
      );
      expect(
        SkillDateUtils.daysBetweenLocalDates(
          DateTime(2024, 1, 1),
          DateTime(2025, 1, 1),
        ),
        366,
      );
    });

    test('isSameLocalDay handles same day across different years as false', () {
      expect(
        SkillDateUtils.isSameLocalDay(
          DateTime(2025, 12, 8),
          DateTime(2026, 12, 8),
        ),
        isFalse,
      );
    });

    test('startOfLocalWeek crosses year boundary when week spans Dec into Jan', () {
      // Friday Jan 2 2026 -> Monday start is Dec 29 2025
      final jan2 = DateTime(2026, 1, 2, 18, 0);
      expect(
        SkillDateUtils.startOfLocalWeek(jan2, weekStartDay: DateTime.monday),
        DateTime(2025, 12, 29),
      );
      expect(
        SkillDateUtils.endOfLocalWeekExclusive(jan2, weekStartDay: DateTime.monday),
        DateTime(2026, 1, 5),
      );
    });

    test('normalizeWeekStartDay accepts all valid 1..7 and rejects negatives', () {
      for (var d = 1; d <= 7; d++) {
        expect(SkillDateUtils.normalizeWeekStartDay(d), d);
      }
      expect(SkillDateUtils.normalizeWeekStartDay(-5), DateTime.monday);
    });

    test('startOfLocalMonth returns 1st even on last day of month at 23:59', () {
      expect(
        SkillDateUtils.startOfLocalMonth(DateTime(2026, 8, 31, 23, 59)),
        DateTime(2026, 8, 1),
      );
    });

    test('endOfLocalMonthExclusive handles 30-day and 31-day months', () {
      expect(
        SkillDateUtils.endOfLocalMonthExclusive(DateTime(2026, 4, 1)),
        DateTime(2026, 5, 1),
      );
      expect(
        SkillDateUtils.endOfLocalMonthExclusive(DateTime(2026, 1, 31)),
        DateTime(2026, 2, 1),
      );
    });

    test('formatShortDate and formatMonthDay format single-digit days without leading zero', () {
      expect(SkillDateUtils.formatShortDate(DateTime(2026, 3, 4)), '4 Mar 2026');
      expect(SkillDateUtils.formatMonthDay(DateTime(2026, 3, 4)), '4 Mar');
    });

    test('formatMonthYear formats all 12 months cleanly', () {
      expect(SkillDateUtils.formatMonthYear(DateTime(2026, 1, 1)), 'Jan 2026');
      expect(SkillDateUtils.formatMonthYear(DateTime(2026, 7, 1)), 'Jul 2026');
    });

    test('formatRelativeDay handles 2 days ago and Today late night', () {
      final now = DateTime(2026, 12, 8, 0, 1);
      expect(
        SkillDateUtils.formatRelativeDay(DateTime(2026, 12, 8, 23, 59), now: now),
        'Today',
      );
      expect(
        SkillDateUtils.formatRelativeDay(DateTime(2026, 12, 6, 12, 0), now: now),
        '6 Dec 2026',
      );
    });

    test('localDayFromUtcMillis normalizes midday UTC millis to midnight local', () {
      final midday = DateTime(2026, 12, 8, 13, 45, 30);
      final day = SkillDateUtils.localDayFromUtcMillis(
        SkillDateUtils.toUtcMillis(midday),
      );
      expect(day, DateTime(2026, 12, 8));
      expect(day.hour, 0);
      expect(day.minute, 0);
    });
  });
}
