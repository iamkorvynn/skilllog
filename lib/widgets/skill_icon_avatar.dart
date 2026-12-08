import 'package:material_ui/material_ui.dart';

import '../core/constants/skill_presets.dart';

/// Rounded icon avatar tinted with a skill's accent color.
class SkillIconAvatar extends StatelessWidget {
  const SkillIconAvatar({
    super.key,
    required this.iconKey,
    required this.color,
    this.size = 44,
  });

  final String iconKey;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Icon(
        SkillPresets.iconForKey(iconKey),
        color: color,
        size: size * 0.52,
      ),
    );
  }
}
