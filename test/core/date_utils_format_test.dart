import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/date_utils.dart';

void main() {
  group('SkillDateUtils intl formatters', () {
    test('formatShortDate formats day month year', () {
      expect(SkillDateUtils.formatShortDate(DateTime(2026, 12, 8)), '8 Dec 2026');
    });

    test('formatMonthDay formats day and abbreviated month', () {
      expect(SkillDateUtils.formatMonthDay(DateTime(2026, 12, 8)), '8 Dec');
    });

    test('formatTime formats 24h HH:mm', () {
      expect(SkillDateUtils.formatTime(DateTime(2026, 12, 8, 9, 5)), '09:05');
    });

    test('formatDateTimeFromUtcMillis formats UTC millis in local time', () {
      final dt = DateTime(2026, 12, 8, 18, 45);
      final ms = SkillDateUtils.toUtcMillis(dt);
      expect(SkillDateUtils.formatDateTimeFromUtcMillis(ms), '8 Dec 2026, 18:45');
    });

    test('formatMonthYear formats month and year', () {
      expect(SkillDateUtils.formatMonthYear(DateTime(2026, 12, 8)), 'Dec 2026');
    });

    test('formatRelativeDay returns Today, Yesterday, or formatted date', () {
      final now = DateTime(2026, 12, 8, 15, 0);
      expect(SkillDateUtils.formatRelativeDay(DateTime(2026, 12, 8, 8, 0), now: now), 'Today');
      expect(SkillDateUtils.formatRelativeDay(DateTime(2026, 12, 7, 22, 0), now: now), 'Yesterday');
      expect(SkillDateUtils.formatRelativeDay(DateTime(2026, 12, 5, 10, 0), now: now), '5 Dec 2026');
    });

    test('formatRelativeDay handles month boundary yesterday and future dates', () {
      final jan1 = DateTime(2026, 1, 1, 9, 0);
      expect(
        SkillDateUtils.formatRelativeDay(DateTime(2025, 12, 31, 23, 0), now: jan1),
        'Yesterday',
      );
      expect(
        SkillDateUtils.formatRelativeDay(DateTime(2026, 1, 2, 9, 0), now: jan1),
        '2 Jan 2026',
      );
    });

    test('formatTime pads midnight and 23:59', () {
      expect(SkillDateUtils.formatTime(DateTime(2026, 12, 8, 0, 0)), '00:00');
      expect(SkillDateUtils.formatTime(DateTime(2026, 12, 8, 23, 59)), '23:59');
    });
  });
}
