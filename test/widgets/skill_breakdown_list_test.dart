import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/models/skill.dart';
import 'package:skilllog/models/stats_models.dart';
import 'package:skilllog/widgets/skill_breakdown_list.dart';

void main() {
  const guitar = Skill(
    id: 1,
    name: 'Guitar',
    category: 'Music',
    colorValue: 0xFFF59E0B,
    iconKey: 'music_note',
    dailyTargetMinutes: 30,
    weeklyTargetMinutes: 150,
    createdAtMs: 1700000000000,
    updatedAtMs: 1700000000000,
  );

  group('SkillBreakdownList', () {
    testWidgets('displays skill breakdown percentages and durations', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SkillBreakdownList(
              items: [
                SkillMinuteBreakdown(
                  skill: guitar,
                  totalMinutes: 90,
                  sessionCount: 3,
                  share: 0.75,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Minutes by Skill'), findsOneWidget);
      expect(find.text('Guitar'), findsOneWidget);
      expect(find.text('1h 30m (75%)'), findsOneWidget);
    });

    testWidgets('shows empty copy when no breakdown items exist', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: SkillBreakdownList(items: [])),
        ),
      );

      expect(find.text('Minutes by Skill'), findsOneWidget);
      expect(find.text('No skill practice logged yet.'), findsOneWidget);
    });
  });
}
