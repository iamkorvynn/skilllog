import 'package:material_ui/material_ui.dart';

/// User-configurable application preferences stored locally in SQLite.
class AppSettings {
  const AppSettings({
    this.globalReminderEnabled = false,
    this.globalReminderHour = 20,
    this.globalReminderMinute = 0,
    this.weekStartDay = DateTime.monday,
    this.themeMode = ThemeMode.dark,
  });

  final bool globalReminderEnabled;
  final int globalReminderHour;
  final int globalReminderMinute;

  /// Weekday integer matching Dart's [DateTime.monday] (1) .. [DateTime.sunday] (7).
  final int weekStartDay;

  final ThemeMode themeMode;

  AppSettings copyWith({
    bool? globalReminderEnabled,
    int? globalReminderHour,
    int? globalReminderMinute,
    int? weekStartDay,
    ThemeMode? themeMode,
  }) {
    return AppSettings(
      globalReminderEnabled:
          globalReminderEnabled ?? this.globalReminderEnabled,
      globalReminderHour: globalReminderHour ?? this.globalReminderHour,
      globalReminderMinute: globalReminderMinute ?? this.globalReminderMinute,
      weekStartDay: weekStartDay ?? this.weekStartDay,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': 1,
      'global_reminder_enabled': globalReminderEnabled ? 1 : 0,
      'global_reminder_hour': globalReminderHour,
      'global_reminder_minute': globalReminderMinute,
      'week_start_day': weekStartDay,
      'theme_mode': themeMode.name,
    };
  }

  factory AppSettings.fromMap(Map<String, Object?> map) {
    final themeName = map['theme_mode'] as String?;
    final parsedTheme = ThemeMode.values.firstWhere(
      (mode) => mode.name == themeName,
      orElse: () => ThemeMode.dark,
    );
    final rawWeekStart = (map['week_start_day'] as int?) ?? DateTime.monday;
    final validWeekStart =
        rawWeekStart >= DateTime.monday && rawWeekStart <= DateTime.sunday
            ? rawWeekStart
            : DateTime.monday;

    return AppSettings(
      globalReminderEnabled: (map['global_reminder_enabled'] as int? ?? 0) == 1,
      globalReminderHour:
          ((map['global_reminder_hour'] as int?) ?? 20).clamp(0, 23),
      globalReminderMinute:
          ((map['global_reminder_minute'] as int?) ?? 0).clamp(0, 59),
      weekStartDay: validWeekStart,
      themeMode: parsedTheme,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AppSettings &&
            other.globalReminderEnabled == globalReminderEnabled &&
            other.globalReminderHour == globalReminderHour &&
            other.globalReminderMinute == globalReminderMinute &&
            other.weekStartDay == weekStartDay &&
            other.themeMode == themeMode);
  }

  @override
  int get hashCode => Object.hash(
    globalReminderEnabled,
    globalReminderHour,
    globalReminderMinute,
    weekStartDay,
    themeMode,
  );
}
