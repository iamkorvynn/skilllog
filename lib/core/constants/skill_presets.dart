import 'package:material_ui/material_ui.dart';

/// Preset skill categories and curated Material icons for SkillLog.
class SkillIconOption {
  const SkillIconOption({
    required this.key,
    required this.label,
    required this.icon,
  });

  final String key;
  final String label;
  final IconData icon;
}

class SkillPresets {
  const SkillPresets._();

  static const List<String> categories = <String>[
    'Music',
    'Design',
    'Coding',
    'Language',
    'Sport',
    'Fitness',
    'Other',
  ];

  static const List<SkillIconOption> icons = <SkillIconOption>[
    SkillIconOption(key: 'music_note', label: 'Music', icon: Icons.music_note_rounded),
    SkillIconOption(key: 'code', label: 'Coding', icon: Icons.code_rounded),
    SkillIconOption(key: 'palette', label: 'Design', icon: Icons.palette_rounded),
    SkillIconOption(key: 'translate', label: 'Language', icon: Icons.translate_rounded),
    SkillIconOption(key: 'sports', label: 'Sport', icon: Icons.sports_basketball_rounded),
    SkillIconOption(key: 'fitness', label: 'Fitness', icon: Icons.fitness_center_rounded),
    SkillIconOption(key: 'piano', label: 'Instrument', icon: Icons.piano_rounded),
    SkillIconOption(key: 'brush', label: 'Art', icon: Icons.brush_rounded),
    SkillIconOption(key: 'terminal', label: 'Systems', icon: Icons.terminal_rounded),
    SkillIconOption(key: 'book', label: 'Study', icon: Icons.menu_book_rounded),
    SkillIconOption(key: 'camera', label: 'Photo', icon: Icons.camera_alt_rounded),
    SkillIconOption(key: 'mic', label: 'Voice', icon: Icons.mic_rounded),
    SkillIconOption(key: 'psychology', label: 'Mind', icon: Icons.psychology_rounded),
    SkillIconOption(key: 'self_improvement', label: 'Focus', icon: Icons.self_improvement_rounded),
    SkillIconOption(key: 'edit', label: 'Writing', icon: Icons.edit_rounded),
    SkillIconOption(key: 'star', label: 'Skill', icon: Icons.star_rounded),
  ];

  static const String defaultIconKey = 'star';

  static IconData iconForKey(String key) {
    for (final option in icons) {
      if (option.key == key) {
        return option.icon;
      }
    }
    return Icons.star_rounded;
  }

  static String labelForIconKey(String key) {
    for (final option in icons) {
      if (option.key == key) {
        return option.label;
      }
    }
    return 'Skill';
  }
}
