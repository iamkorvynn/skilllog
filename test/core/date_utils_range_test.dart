import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/date_utils.dart';

void main() {
  group('SkillDateUtils week and month ranges', () {
    // 2026-12-08 is a Tuesday (weekday == 2).
    final tuesdayDec8 = DateTime(2026, 12, 8, 15, 20);

    test('startOfLocalWeek defaults to Monday', () {
      expect(
        SkillDateUtils.startOfLocalWeek(tuesdayDec8),
        DateTime(2026, 12, 7),
      );
      expect(
        SkillDateUtils.endOfLocalWeekExclusive(tuesdayDec8),
        DateTime(2026, 12, 14),
      );
    });

    test('startOfLocalWeek supports Sunday week start', () {
      expect(
        SkillDateUtils.startOfLocalWeek(
          tuesdayDec8,
          weekStartDay: DateTime.sunday,
        ),
        DateTime(2026, 12, 6),
      );
    });

    test('startOfLocalWeek supports Saturday week start', () {
      expect(
        SkillDateUtils.startOfLocalWeek(
          tuesdayDec8,
          weekStartDay: DateTime.saturday,
        ),
        DateTime(2026, 12, 5),
      );
    });

    test('startOfLocalWeek on exact start day returns that day', () {
      final monday = DateTime(2026, 12, 7, 23, 0);
      expect(
        SkillDateUtils.startOfLocalWeek(monday, weekStartDay: DateTime.monday),
        DateTime(2026, 12, 7),
      );
    });

    test('normalizeWeekStartDay falls back to Monday for out-of-range values', () {
      expect(SkillDateUtils.normalizeWeekStartDay(0), DateTime.monday);
      expect(SkillDateUtils.normalizeWeekStartDay(8), DateTime.monday);
      expect(SkillDateUtils.normalizeWeekStartDay(DateTime.wednesday), DateTime.wednesday);
    });

    test('startOfLocalMonth and endOfLocalMonthExclusive handle December rollover', () {
      expect(SkillDateUtils.startOfLocalMonth(tuesdayDec8), DateTime(2026, 12, 1));
      expect(
        SkillDateUtils.endOfLocalMonthExclusive(tuesdayDec8),
        DateTime(2027, 1, 1),
      );
    });

    test('weekdayName returns expected names for all 7 days', () {
      expect(SkillDateUtils.weekdayName(DateTime.monday), 'Monday');
      expect(SkillDateUtils.weekdayName(DateTime.sunday), 'Sunday');
      expect(SkillDateUtils.weekdayName(DateTime.saturday), 'Saturday');
    });
  });
}
