import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Initializes `timezone` local time-zone database and computes future [tz.TZDateTime]s.
class TimezoneHelper {
  const TimezoneHelper._();

  static bool _initialized = false;

  /// Initializes timezone data (idempotent) and sets [tz.local] from the device offset.
  static void initializeLocalTimeZone({DateTime? referenceNow}) {
    if (!_initialized) {
      tzdata.initializeTimeZones();
      _initialized = true;
    }

    final now = referenceNow ?? DateTime.now();
    final location = resolveLocationForOffset(
      offsetMs: now.timeZoneOffset.inMilliseconds,
      zoneName: now.timeZoneName,
    );
    tz.setLocalLocation(location);
  }

  /// Resolves a [tz.Location] matching [zoneName] or [offsetMs] in the timezone database.
  static tz.Location resolveLocationForOffset({
    required int offsetMs,
    String? zoneName,
  }) {
    final locations = tz.timeZoneDatabase.locations;
    if (zoneName != null && locations.containsKey(zoneName)) {
      return locations[zoneName]!;
    }

    tz.Location? offsetMatch;
    for (final loc in locations.values) {
      final currentTz = loc.currentTimeZone;
      if (currentTz.offset.inMilliseconds == offsetMs) {
        if (zoneName != null && currentTz.abbreviation == zoneName) {
          return loc;
        }
        offsetMatch ??= loc;
      }
    }
    return offsetMatch ?? tz.UTC;
  }

  /// Computes the next strictly-future [tz.TZDateTime] at [hour]:[minute] in [tz.local].
  /// When [skipToday] is true, the earliest scheduled day is tomorrow.
  static tz.TZDateTime nextScheduledDateTime({
    required int hour,
    required int minute,
    bool skipToday = false,
    tz.TZDateTime? now,
  }) {
    if (!_initialized) {
      initializeLocalTimeZone();
    }
    final current = now ?? tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      current.year,
      current.month,
      current.day,
      hour.clamp(0, 23),
      minute.clamp(0, 59),
    );
    if (skipToday || !scheduled.isAfter(current)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
