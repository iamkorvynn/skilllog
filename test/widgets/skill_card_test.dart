import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/models/skill.dart';
import 'package:skilllog/models/stats_models.dart';
import 'package:skilllog/widgets/skill_card.dart';

void main() {
  const skill = Skill(
    id: 1,
    name: 'Acoustic Guitar',
    category: 'Music',
    colorValue: 0xFFF59E0B,
    iconKey: 'music_note',
    dailyTargetMinutes: 30,
    weeklyTargetMinutes: 150,
    isFocus: true,
    createdAtMs: 1700000000000,
    updatedAtMs: 1700000000000,
  );

  const stats = SkillStats(
    skillId: 1,
    totalMinutes: 120,
    sessionCount: 4,
    averageMinutes: 30,
    currentStreak: 3,
    bestStreak: 5,
    minutesToday: 20,
    minutesThisWeek: 90,
    dailyTargetMinutes: 30,
    weeklyTargetMinutes: 150,
    practicedToday: true,
  );

  group('SkillCard', () {
    testWidgets('renders skill info, FOCUS badge, streak, and triggers callbacks', (tester) async {
      var tapped = false;
      var logged = false;
      var timed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SkillCard(
              skill: skill,
              stats: stats,
              onTap: () => tapped = true,
              onQuickLog: () => logged = true,
              onQuickTimer: () => timed = true,
            ),
          ),
        ),
      );

      expect(find.text('Acoustic Guitar'), findsOneWidget);
      expect(find.text('Music'), findsOneWidget);
      expect(find.text('FOCUS'), findsOneWidget);
      expect(find.text('3d'), findsOneWidget);
      expect(find.text('20m / 30m'), findsOneWidget);
      expect(find.text('1h 30m / 2h 30m'), findsOneWidget);

      await tester.tap(find.byTooltip('Quick log'));
      await tester.pump();
      expect(logged, isTrue);

      await tester.tap(find.byTooltip('Start timer'));
      await tester.pump();
      expect(timed, isTrue);

      await tester.tap(find.text('Acoustic Guitar'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('hides FOCUS badge and target bars when targets are zero', (tester) async {
      const noTargetSkill = Skill(
        id: 2,
        name: 'Freeform Sketch',
        category: 'Design',
        colorValue: 0xFF14B8A6,
        iconKey: 'brush',
        dailyTargetMinutes: 0,
        weeklyTargetMinutes: 0,
        isFocus: false,
        createdAtMs: 1700000000000,
        updatedAtMs: 1700000000000,
      );
      const zeroStats = SkillStats(
        skillId: 2,
        totalMinutes: 0,
        sessionCount: 0,
        averageMinutes: 0,
        currentStreak: 0,
        bestStreak: 0,
        minutesToday: 0,
        minutesThisWeek: 0,
        dailyTargetMinutes: 0,
        weeklyTargetMinutes: 0,
        practicedToday: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SkillCard(
              skill: noTargetSkill,
              stats: zeroStats,
              onTap: () {},
              onQuickLog: () {},
              onQuickTimer: () {},
            ),
          ),
        ),
      );

      expect(find.text('FOCUS'), findsNothing);
      expect(find.text('Today'), findsNothing);
      expect(find.text('Week'), findsNothing);
      expect(find.text('0m total · 0 sessions'), findsOneWidget);
    });
  });
}
