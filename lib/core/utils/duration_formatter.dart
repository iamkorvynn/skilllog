/// Formatting and rounding helpers for practice durations and stopwatch readouts.
class DurationFormatter {
  const DurationFormatter._();

  /// Formats [duration] as `HH:MM:SS` when >= 1 hour, or `MM:SS` otherwise.
  static String formatStopwatch(Duration duration) {
    final safe = duration.isNegative ? Duration.zero : duration;
    final hours = safe.inHours;
    final minutes = safe.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = safe.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  /// Formats whole [minutes] concisely (e.g., `0m`, `45m`, `1h`, `1h 30m`).
  static String formatMinutes(int minutes) {
    final safe = minutes < 0 ? 0 : minutes;
    if (safe < 60) {
      return '${safe}m';
    }
    final hours = safe ~/ 60;
    final rem = safe % 60;
    if (rem == 0) {
      return '${hours}h';
    }
    return '${hours}h ${rem}m';
  }

  /// Converts elapsed stopwatch [duration] to saved session minutes:
  /// rounds down to whole minutes, with a minimum of 1 minute.
  static int roundElapsedMinutes(Duration duration) {
    if (duration.isNegative) {
      return 1;
    }
    final wholeMinutes = duration.inMinutes;
    return wholeMinutes < 1 ? 1 : wholeMinutes;
  }

  /// Formats an [hour] and [minute] as `HH:mm`.
  static String formatTimeOfDay(int hour, int minute) {
    final h = hour.clamp(0, 23).toString().padLeft(2, '0');
    final m = minute.clamp(0, 59).toString().padLeft(2, '0');
    return '$h:$m';
  }
}
