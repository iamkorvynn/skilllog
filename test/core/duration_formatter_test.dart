import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/duration_formatter.dart';

void main() {
  group('DurationFormatter', () {
    test('formatStopwatch formats MM:SS under one hour', () {
      expect(DurationFormatter.formatStopwatch(Duration.zero), '00:00');
      expect(
        DurationFormatter.formatStopwatch(const Duration(minutes: 4, seconds: 9)),
        '04:09',
      );
      expect(
        DurationFormatter.formatStopwatch(const Duration(minutes: 59, seconds: 59)),
        '59:59',
      );
    });

    test('formatStopwatch formats HH:MM:SS at or above one hour', () {
      expect(
        DurationFormatter.formatStopwatch(const Duration(hours: 1)),
        '01:00:00',
      );
      expect(
        DurationFormatter.formatStopwatch(
          const Duration(hours: 2, minutes: 5, seconds: 33),
        ),
        '02:05:33',
      );
    });

    test('formatStopwatch clamps negative durations to zero', () {
      expect(
        DurationFormatter.formatStopwatch(const Duration(seconds: -10)),
        '00:00',
      );
    });

    test('formatMinutes handles minutes, exact hours, and hours+minutes', () {
      expect(DurationFormatter.formatMinutes(-5), '0m');
      expect(DurationFormatter.formatMinutes(0), '0m');
      expect(DurationFormatter.formatMinutes(45), '45m');
      expect(DurationFormatter.formatMinutes(60), '1h');
      expect(DurationFormatter.formatMinutes(95), '1h 35m');
    });

    test('roundElapsedMinutes floors whole minutes with minimum 1', () {
      expect(DurationFormatter.roundElapsedMinutes(Duration.zero), 1);
      expect(
        DurationFormatter.roundElapsedMinutes(const Duration(seconds: 59)),
        1,
      );
      expect(
        DurationFormatter.roundElapsedMinutes(const Duration(seconds: 60)),
        1,
      );
      expect(
        DurationFormatter.roundElapsedMinutes(const Duration(seconds: 119)),
        1,
      );
      expect(
        DurationFormatter.roundElapsedMinutes(const Duration(minutes: 12, seconds: 45)),
        12,
      );
    });

    test('formatTimeOfDay pads and clamps hour and minute', () {
      expect(DurationFormatter.formatTimeOfDay(7, 5), '07:05');
      expect(DurationFormatter.formatTimeOfDay(20, 0), '20:00');
      expect(DurationFormatter.formatTimeOfDay(25, 90), '23:59');
    });

    test('formatMinutes handles single minute and multi-hour exact boundaries', () {
      expect(DurationFormatter.formatMinutes(1), '1m');
      expect(DurationFormatter.formatMinutes(59), '59m');
      expect(DurationFormatter.formatMinutes(120), '2h');
      expect(DurationFormatter.formatMinutes(121), '2h 1m');
    });

    test('roundElapsedMinutes handles negative durations and multi-hour sessions', () {
      expect(DurationFormatter.roundElapsedMinutes(const Duration(seconds: -5)), 1);
      expect(DurationFormatter.roundElapsedMinutes(const Duration(milliseconds: 500)), 1);
      expect(
        DurationFormatter.roundElapsedMinutes(const Duration(hours: 1, minutes: 30, seconds: 59)),
        90,
      );
    });

    test('formatTimeOfDay clamps negative values to 00:00', () {
      expect(DurationFormatter.formatTimeOfDay(-3, -15), '00:00');
      expect(DurationFormatter.formatTimeOfDay(0, 0), '00:00');
    });
  });
}
