import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/services/timezone_helper.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  group('TimezoneHelper', () {
    setUp(() {
      TimezoneHelper.initializeLocalTimeZone();
    });

    test('resolveLocationForOffset resolves IANA name and IST offset', () {
      final kolkata = TimezoneHelper.resolveLocationForOffset(
        offsetMs: const Duration(hours: 5, minutes: 30).inMilliseconds,
        zoneName: 'Asia/Kolkata',
      );
      expect(kolkata.name, 'Asia/Kolkata');

      final istFallback = TimezoneHelper.resolveLocationForOffset(
        offsetMs: const Duration(hours: 5, minutes: 30).inMilliseconds,
        zoneName: 'IST',
      );
      expect(istFallback.currentTimeZone.offset.inMilliseconds, 19800000);
    });

    test('nextScheduledDateTime schedules today if time is in the future', () {
      final now = tz.TZDateTime(tz.local, 2026, 12, 8, 10, 0);
      final next = TimezoneHelper.nextScheduledDateTime(
        hour: 20,
        minute: 30,
        now: now,
      );
      expect(next.year, 2026);
      expect(next.month, 12);
      expect(next.day, 8);
      expect(next.hour, 20);
      expect(next.minute, 30);
    });

    test('nextScheduledDateTime rolls to tomorrow if time already passed', () {
      final now = tz.TZDateTime(tz.local, 2026, 12, 8, 21, 0);
      final next = TimezoneHelper.nextScheduledDateTime(
        hour: 20,
        minute: 30,
        now: now,
      );
      expect(next.year, 2026);
      expect(next.month, 12);
      expect(next.day, 9);
      expect(next.hour, 20);
      expect(next.minute, 30);
    });

    test('nextScheduledDateTime skips today when skipToday is true', () {
      final now = tz.TZDateTime(tz.local, 2026, 12, 8, 10, 0);
      final next = TimezoneHelper.nextScheduledDateTime(
        hour: 20,
        minute: 30,
        skipToday: true,
        now: now,
      );
      expect(next.day, 9);
      expect(next.hour, 20);
      expect(next.minute, 30);
    });

    test('nextScheduledDateTime rolls to tomorrow on exact minute equality', () {
      final now = tz.TZDateTime(tz.local, 2026, 12, 8, 20, 30);
      final next = TimezoneHelper.nextScheduledDateTime(
        hour: 20,
        minute: 30,
        now: now,
      );
      expect(next.day, 9);
      expect(next.hour, 20);
      expect(next.minute, 30);
    });

    test('nextScheduledDateTime clamps out-of-range hour and minute', () {
      final now = tz.TZDateTime(tz.local, 2026, 12, 8, 10, 0);
      final next = TimezoneHelper.nextScheduledDateTime(
        hour: 99,
        minute: -10,
        now: now,
      );
      expect(next.hour, 23);
      expect(next.minute, 0);
    });

    test('resolveLocationForOffset handles negative offsets and falls back to UTC', () {
      final ny = TimezoneHelper.resolveLocationForOffset(
        offsetMs: const Duration(hours: -5).inMilliseconds,
        zoneName: 'America/New_York',
      );
      expect(ny.name, 'America/New_York');

      final fallback = TimezoneHelper.resolveLocationForOffset(
        offsetMs: 123456789,
        zoneName: 'Mars/Olympus',
      );
      expect(fallback, tz.UTC);
    });
  });
}
