import 'package:intl/intl.dart';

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

  /// Normalizes [weekStartDay] into [DateTime.monday]..[DateTime.sunday] (1..7).
  static int normalizeWeekStartDay(int weekStartDay) {
    if (weekStartDay < DateTime.monday || weekStartDay > DateTime.sunday) {
      return DateTime.monday;
    }
    return weekStartDay;
  }

  /// Returns local midnight of the start of the week containing [date],
  /// using [weekStartDay] (1 = Monday .. 7 = Sunday).
  static DateTime startOfLocalWeek(
    DateTime date, {
    int weekStartDay = DateTime.monday,
  }) {
    final d = startOfLocalDay(date);
    final targetStart = normalizeWeekStartDay(weekStartDay);
    final diff = (d.weekday - targetStart + 7) % 7;
    return addLocalDays(d, -diff);
  }

  /// Exclusive local midnight end of the week containing [date].
  static DateTime endOfLocalWeekExclusive(
    DateTime date, {
    int weekStartDay = DateTime.monday,
  }) {
    return addLocalDays(
      startOfLocalWeek(date, weekStartDay: weekStartDay),
      7,
    );
  }

  /// Local midnight of the 1st of the month containing [date].
  static DateTime startOfLocalMonth(DateTime date) {
    final d = startOfLocalDay(date);
    return DateTime(d.year, d.month, 1);
  }

  /// Exclusive local midnight of the 1st of the following month.
  static DateTime endOfLocalMonthExclusive(DateTime date) {
    final d = startOfLocalDay(date);
    return DateTime(d.year, d.month + 1, 1);
  }

  /// Human-readable weekday name for [weekday] (1 = Monday .. 7 = Sunday).
  static String weekdayName(int weekday) {
    switch (normalizeWeekStartDay(weekday)) {
      case DateTime.monday:
        return 'Monday';
      case DateTime.tuesday:
        return 'Tuesday';
      case DateTime.wednesday:
        return 'Wednesday';
      case DateTime.thursday:
        return 'Thursday';
      case DateTime.friday:
        return 'Friday';
      case DateTime.saturday:
        return 'Saturday';
      case DateTime.sunday:
        return 'Sunday';
      default:
        return 'Monday';
    }
  }

  static final DateFormat _shortDateFormat = DateFormat('d MMM yyyy');
  static final DateFormat _monthDayFormat = DateFormat('d MMM');
  static final DateFormat _timeFormat = DateFormat('HH:mm');
  static final DateFormat _dateTimeFormat = DateFormat('d MMM yyyy, HH:mm');
  static final DateFormat _monthYearFormat = DateFormat('MMM yyyy');

  static String formatShortDate(DateTime date) =>
      _shortDateFormat.format(date.toLocal());

  static String formatMonthDay(DateTime date) =>
      _monthDayFormat.format(date.toLocal());

  static String formatTime(DateTime date) =>
      _timeFormat.format(date.toLocal());

  static String formatDateTimeFromUtcMillis(int utcMillis) =>
      _dateTimeFormat.format(toLocalFromUtcMillis(utcMillis));

  static String formatMonthYear(DateTime date) =>
      _monthYearFormat.format(date.toLocal());

  static String formatRelativeDay(DateTime date, {DateTime? now}) {
    final today = startOfLocalDay(now ?? DateTime.now());
    final target = startOfLocalDay(date);
    final diff = daysBetweenLocalDates(target, today);
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return formatShortDate(target);
  }
}
