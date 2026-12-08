import 'package:material_ui/material_ui.dart';

/// Represents a tracked skill with targets, visual identity, focus state, and reminder settings.
class Skill {
  const Skill({
    this.id,
    required this.name,
    required this.category,
    required this.colorValue,
    required this.iconKey,
    required this.dailyTargetMinutes,
    required this.weeklyTargetMinutes,
    this.notes = '',
    this.isFocus = false,
    this.reminderEnabled = false,
    this.reminderHour,
    this.reminderMinute,
    required this.createdAtMs,
    required this.updatedAtMs,
  }) : assert(dailyTargetMinutes >= 0, 'dailyTargetMinutes must be >= 0'),
       assert(weeklyTargetMinutes >= 0, 'weeklyTargetMinutes must be >= 0');

  final int? id;
  final String name;
  final String category;
  final int colorValue;
  final String iconKey;
  final int dailyTargetMinutes;
  final int weeklyTargetMinutes;
  final String notes;
  final bool isFocus;
  final bool reminderEnabled;
  final int? reminderHour;
  final int? reminderMinute;
  final int createdAtMs;
  final int updatedAtMs;

  Color get color => Color(colorValue);

  bool get hasCustomReminderTime =>
      reminderHour != null && reminderMinute != null;

  Skill copyWith({
    int? id,
    String? name,
    String? category,
    int? colorValue,
    String? iconKey,
    int? dailyTargetMinutes,
    int? weeklyTargetMinutes,
    String? notes,
    bool? isFocus,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    bool clearReminderTime = false,
    int? createdAtMs,
    int? updatedAtMs,
  }) {
    return Skill(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      colorValue: colorValue ?? this.colorValue,
      iconKey: iconKey ?? this.iconKey,
      dailyTargetMinutes: dailyTargetMinutes ?? this.dailyTargetMinutes,
      weeklyTargetMinutes: weeklyTargetMinutes ?? this.weeklyTargetMinutes,
      notes: notes ?? this.notes,
      isFocus: isFocus ?? this.isFocus,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour:
          clearReminderTime ? null : (reminderHour ?? this.reminderHour),
      reminderMinute:
          clearReminderTime ? null : (reminderMinute ?? this.reminderMinute),
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'name': name,
      'category': category,
      'color_value': colorValue,
      'icon_key': iconKey,
      'daily_target_minutes': dailyTargetMinutes,
      'weekly_target_minutes': weeklyTargetMinutes,
      'notes': notes,
      'is_focus': isFocus ? 1 : 0,
      'reminder_enabled': reminderEnabled ? 1 : 0,
      'reminder_hour': reminderHour,
      'reminder_minute': reminderMinute,
      'created_at_ms': createdAtMs,
      'updated_at_ms': updatedAtMs,
    };
  }

  factory Skill.fromMap(Map<String, Object?> map) {
    return Skill(
      id: map['id'] as int?,
      name: map['name'] as String,
      category: map['category'] as String,
      colorValue: map['color_value'] as int,
      iconKey: map['icon_key'] as String,
      dailyTargetMinutes: map['daily_target_minutes'] as int,
      weeklyTargetMinutes: map['weekly_target_minutes'] as int,
      notes: (map['notes'] as String?) ?? '',
      isFocus: (map['is_focus'] as int? ?? 0) == 1,
      reminderEnabled: (map['reminder_enabled'] as int? ?? 0) == 1,
      reminderHour: map['reminder_hour'] as int?,
      reminderMinute: map['reminder_minute'] as int?,
      createdAtMs: map['created_at_ms'] as int,
      updatedAtMs: map['updated_at_ms'] as int,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is Skill &&
            other.id == id &&
            other.name == name &&
            other.category == category &&
            other.colorValue == colorValue &&
            other.iconKey == iconKey &&
            other.dailyTargetMinutes == dailyTargetMinutes &&
            other.weeklyTargetMinutes == weeklyTargetMinutes &&
            other.notes == notes &&
            other.isFocus == isFocus &&
            other.reminderEnabled == reminderEnabled &&
            other.reminderHour == reminderHour &&
            other.reminderMinute == reminderMinute &&
            other.createdAtMs == createdAtMs &&
            other.updatedAtMs == updatedAtMs);
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    category,
    colorValue,
    iconKey,
    dailyTargetMinutes,
    weeklyTargetMinutes,
    notes,
    isFocus,
    reminderEnabled,
    reminderHour,
    reminderMinute,
    createdAtMs,
    updatedAtMs,
  );
}
