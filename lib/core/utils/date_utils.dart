/// Utilities for UTC epoch millisecond storage and local calendar day math.
///
/// All timestamps are stored as UTC epoch milliseconds in SQLite and converted
/// to local [DateTime] when computing calendar days, streaks, and display text.
class SkillDateUtils {
  const SkillDateUtils._();

  /// Converts UTC epoch milliseconds to a local [DateTime].
  static DateTime toLocalFromUtcMillis(int utcMillis) {
    return DateTime.fromMillisecondsSinceEpoch(utcMillis, isUtc: true).toLocal();
  }

  /// Converts a [DateTime] to UTC epoch milliseconds.
  static int toUtcMillis(DateTime dateTime) {
    return dateTime.toUtc().millisecondsSinceEpoch;
  }

  /// Normalizes a local [DateTime] to midnight (00:00:00.000) in local time.
  static DateTime startOfLocalDay(DateTime dateTime) {
    final local = dateTime.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// Returns the local calendar day for UTC epoch milliseconds.
  static DateTime localDayFromUtcMillis(int utcMillis) {
    return startOfLocalDay(toLocalFromUtcMillis(utcMillis));
  }

  /// Returns a stable YYYY-MM-DD key for a local calendar day.
  static String localDayKey(DateTime localDate) {
    final d = startOfLocalDay(localDate);
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  /// Returns true when [a] and [b] fall on the same local calendar day.
  static bool isSameLocalDay(DateTime a, DateTime b) {
    final da = startOfLocalDay(a);
    final db = startOfLocalDay(b);
    return da.year == db.year && da.month == db.month && da.day == db.day;
  }

  /// Adds [days] calendar days in local time without DST hour drift.
  static DateTime addLocalDays(DateTime date, int days) {
    final d = startOfLocalDay(date);
    return DateTime(d.year, d.month, d.day + days);
  }

  /// Whole calendar day difference (`to - from`) ignoring time-of-day and DST.
  static int daysBetweenLocalDates(DateTime from, DateTime to) {
    final a = startOfLocalDay(from);
    final b = startOfLocalDay(to);
    final utcA = DateTime.utc(a.year, a.month, a.day);
    final utcB = DateTime.utc(b.year, b.month, b.day);
    return utcB.difference(utcA).inDays;
  }
}
