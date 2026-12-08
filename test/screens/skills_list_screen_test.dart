import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/screens/skills_list_screen.dart';
import 'package:skilllog/services/notification_adapter.dart';
import 'package:skilllog/state/skill_log_controller.dart';
import 'package:skilllog/state/timer_controller.dart';
import '../helpers/test_db_helper.dart';

void main() {
  group('SkillsListScreen', () {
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

    testWidgets('shows empty state when no skills are present', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SkillsListScreen(
            controller: controller,
            timerController: timerController,
          ),
        ),
      );

      expect(find.text('No skills tracked yet'), findsOneWidget);
      expect(find.text('Add First Skill'), findsOneWidget);
    });

    testWidgets('searches skills by name and filters by category', (tester) async {
      await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );
      await controller.addSkill(
        name: 'Rust Systems',
        category: 'Coding',
        colorValue: 0xFF14B8A6,
        iconKey: 'code',
        dailyTargetMinutes: 45,
        weeklyTargetMinutes: 200,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SkillsListScreen(
            controller: controller,
            timerController: timerController,
          ),
        ),
      );

      expect(find.text('Guitar'), findsOneWidget);
      expect(find.text('Rust Systems'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('skills_search_field')),
        'rust',
      );
      await tester.pump();

      expect(find.text('Rust Systems'), findsOneWidget);
      expect(find.text('Guitar'), findsNothing);

      await tester.enterText(
        find.byKey(const ValueKey('skills_search_field')),
        '',
      );
      await tester.pump();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Music'));
      await tester.pump();

      expect(find.text('Guitar'), findsOneWidget);
      expect(find.text('Rust Systems'), findsNothing);
    });
  });
}
