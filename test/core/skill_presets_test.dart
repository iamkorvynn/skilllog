import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/core/constants/skill_presets.dart';

void main() {
  group('SkillPresets', () {
    test('categories include all 7 required presets', () {
      expect(
        SkillPresets.categories,
        const <String>[
          'Music',
          'Design',
          'Coding',
          'Language',
          'Sport',
          'Fitness',
          'Other',
        ],
      );
    });

    test('icons have unique keys and non-empty labels', () {
      final keys = SkillPresets.icons.map((e) => e.key).toSet();
      expect(keys.length, SkillPresets.icons.length);
      for (final option in SkillPresets.icons) {
        expect(option.label.trim(), isNotEmpty);
      }
    });

    test('iconForKey resolves known keys and falls back to star', () {
      expect(SkillPresets.iconForKey('music_note'), Icons.music_note_rounded);
      expect(SkillPresets.iconForKey('code'), Icons.code_rounded);
      expect(SkillPresets.iconForKey('unknown_key'), Icons.star_rounded);
    });

    test('labelForIconKey resolves known keys and falls back to Skill', () {
      expect(SkillPresets.labelForIconKey('piano'), 'Instrument');
      expect(SkillPresets.labelForIconKey('missing'), 'Skill');
    });

    test('every preset icon key resolves back to its own IconData and label', () {
      for (final option in SkillPresets.icons) {
        expect(SkillPresets.iconForKey(option.key), option.icon);
        expect(SkillPresets.labelForIconKey(option.key), option.label);
      }
    });

    test('defaultIconKey exists in icons list', () {
      expect(
        SkillPresets.icons.any((e) => e.key == SkillPresets.defaultIconKey),
        isTrue,
      );
    });
  });
}
