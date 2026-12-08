import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/main.dart';
import 'package:skilllog/services/notification_adapter.dart';
import 'package:skilllog/state/skill_log_controller.dart';
import 'package:skilllog/state/timer_controller.dart';
import 'helpers/test_db_helper.dart';

void main() {
  group('SkillLogApp smoke & navigation', () {
    late DatabaseHelper dbHelper;
    late SkillLogController controller;
    late TimerController timerController;

    setUp(() async {
      dbHelper = await createTestDatabaseHelper();
      controller = SkillLogController(
        dbHelper: dbHelper,
        notificationAdapter: FakeNotificationAdapter(),
        clock: () => DateTime(2026, 12, 8, 12, 0),
      );
      timerController = TimerController();
      await controller.initialize();
    });

    tearDown(() async {
      timerController.dispose();
      controller.dispose();
      await dbHelper.close();
    });

    testWidgets('boots empty and switches across all 5 navigation tabs', (tester) async {
      await tester.pumpWidget(
        SkillLogApp(
          controller: controller,
          timerController: timerController,
        ),
      );

      expect(find.text('Ready for Day 1'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('nav_skills')));
      await tester.pump();
      expect(find.text('No skills tracked yet'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('nav_timer')));
      await tester.pump();
      expect(find.text('No skills to time yet'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('nav_stats')));
      await tester.pump();
      expect(find.text('No practice data yet'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('nav_settings')));
      await tester.pump();
      expect(find.text('Daily practice reminders'), findsOneWidget);
    });

    testWidgets('shows active timer badge on Timer tab while running or paused', (tester) async {
      await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );

      await tester.pumpWidget(
        SkillLogApp(
          controller: controller,
          timerController: timerController,
        ),
      );

      Badge timerBadge() => tester.widget<Badge>(
        find.descendant(
          of: find.byKey(const ValueKey('nav_timer')),
          matching: find.byType(Badge),
        ),
      );

      expect(timerBadge().isLabelVisible, isFalse);

      timerController.start(skillId: controller.skills.first.id);
      await tester.pump();
      expect(timerBadge().isLabelVisible, isTrue);

      timerController.pause();
      await tester.pump();
      expect(timerBadge().isLabelVisible, isTrue);

      timerController.reset();
      await tester.pump();
      expect(timerBadge().isLabelVisible, isFalse);
    });
  });
}
