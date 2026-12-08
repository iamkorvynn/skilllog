import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/duration_formatter.dart';

void main() {
  group('DurationFormatter edge cases', () {
    test('formatStopwatch formats 1 second and 59 seconds', () {
      expect(DurationFormatter.formatStopwatch(const Duration(seconds: 1)), '00:01');
      expect(DurationFormatter.formatStopwatch(const Duration(seconds: 59)), '00:59');
    });

    test('formatStopwatch switches from MM:SS to HH:MM:SS at 3600 seconds', () {
      expect(
        DurationFormatter.formatStopwatch(const Duration(seconds: 3599)),
        '59:59',
      );
      expect(
        DurationFormatter.formatStopwatch(const Duration(seconds: 3600)),
        '01:00:00',
      );
    });

    test('formatStopwatch handles 10+ hours without truncating digits', () {
      expect(
        DurationFormatter.formatStopwatch(
          const Duration(hours: 12, minutes: 34, seconds: 56),
        ),
        '12:34:56',
      );
    });

    test('formatStopwatch ignores sub-second milliseconds', () {
      expect(
        DurationFormatter.formatStopwatch(const Duration(seconds: 5, milliseconds: 999)),
        '00:05',
      );
    });

    test('formatMinutes formats 0 and negative values as 0m', () {
      expect(DurationFormatter.formatMinutes(0), '0m');
      expect(DurationFormatter.formatMinutes(-1), '0m');
      expect(DurationFormatter.formatMinutes(-999), '0m');
    });

    test('formatMinutes formats single-digit and boundary minutes', () {
      expect(DurationFormatter.formatMinutes(1), '1m');
      expect(DurationFormatter.formatMinutes(9), '9m');
      expect(DurationFormatter.formatMinutes(59), '59m');
    });

    test('formatMinutes formats exact hours cleanly', () {
      expect(DurationFormatter.formatMinutes(60), '1h');
      expect(DurationFormatter.formatMinutes(180), '3h');
      expect(DurationFormatter.formatMinutes(1440), '24h');
    });

    test('formatMinutes formats hours and remaining minutes cleanly', () {
      expect(DurationFormatter.formatMinutes(61), '1h 1m');
      expect(DurationFormatter.formatMinutes(125), '2h 5m');
      expect(DurationFormatter.formatMinutes(10080), '168h');
    });

    test('roundElapsedMinutes returns 1 for 0s through 119s', () {
      expect(DurationFormatter.roundElapsedMinutes(Duration.zero), 1);
      expect(DurationFormatter.roundElapsedMinutes(const Duration(seconds: 1)), 1);
      expect(DurationFormatter.roundElapsedMinutes(const Duration(seconds: 60)), 1);
      expect(DurationFormatter.roundElapsedMinutes(const Duration(seconds: 119)), 1);
    });

    test('roundElapsedMinutes floors exact minute boundaries >= 2m', () {
      expect(DurationFormatter.roundElapsedMinutes(const Duration(seconds: 120)), 2);
      expect(DurationFormatter.roundElapsedMinutes(const Duration(seconds: 179)), 2);
      expect(DurationFormatter.roundElapsedMinutes(const Duration(seconds: 180)), 3);
    });

    test('roundElapsedMinutes handles large multi-hour durations', () {
      expect(
        DurationFormatter.roundElapsedMinutes(const Duration(hours: 3, minutes: 14, seconds: 59)),
        194,
      );
    });

    test('formatTimeOfDay pads single digits', () {
      expect(DurationFormatter.formatTimeOfDay(0, 5), '00:05');
      expect(DurationFormatter.formatTimeOfDay(9, 0), '09:00');
      expect(DurationFormatter.formatTimeOfDay(9, 9), '09:09');
    });

    test('formatTimeOfDay preserves valid 2-digit hours and minutes', () {
      expect(DurationFormatter.formatTimeOfDay(14, 45), '14:45');
      expect(DurationFormatter.formatTimeOfDay(23, 59), '23:59');
    });

    test('formatTimeOfDay clamps out-of-range high values', () {
      expect(DurationFormatter.formatTimeOfDay(24, 60), '23:59');
      expect(DurationFormatter.formatTimeOfDay(999, 999), '23:59');
    });

    test('formatTimeOfDay clamps negative hour or minute independently', () {
      expect(DurationFormatter.formatTimeOfDay(-5, 30), '00:30');
      expect(DurationFormatter.formatTimeOfDay(10, -1), '10:00');
    });
  });
}
