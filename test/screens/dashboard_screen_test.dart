import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/screens/dashboard_screen.dart';
import 'package:skilllog/services/notification_adapter.dart';
import 'package:skilllog/state/skill_log_controller.dart';
import 'package:skilllog/state/timer_controller.dart';
import '../helpers/test_db_helper.dart';

void main() {
  group('DashboardScreen', () {
    late DatabaseHelper dbHelper;
    late SkillLogController controller;
    late TimerController timerController;

    setUp(() async {
      dbHelper = await createTestDatabaseHelper();
      controller = SkillLogController(
        dbHelper: dbHelper,
        notificationAdapter: FakeNotificationAdapter(),
        clock: () => DateTime(2026, 12, 8, 15, 0),
      );
      timerController = TimerController();
      await controller.initialize();
    });

    tearDown(() async {
      timerController.dispose();
      controller.dispose();
      await dbHelper.close();
    });

    testWidgets('starts empty with zero demo data', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: DashboardScreen(
            controller: controller,
            timerController: timerController,
          ),
        ),
      );

      expect(find.text('Ready for Day 1'), findsOneWidget);
      expect(find.text('Add Your First Skill'), findsOneWidget);
      expect(find.text('Guitar'), findsNothing);
    });

    testWidgets('shows today minutes, targets hit, focus skill, streaks, and quick timer', (tester) async {
      final guitar = await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
        isFocus: true,
      );
      await controller.addSkill(
        name: 'Coding',
        category: 'Coding',
        colorValue: 0xFF14B8A6,
        iconKey: 'code',
        dailyTargetMinutes: 45,
        weeklyTargetMinutes: 200,
      );

      await controller.logSession(
        skillId: guitar.id!,
        practicedAt: DateTime(2026, 12, 7, 19, 0),
        durationMinutes: 20,
        rating: 4,
      );
      await controller.logSession(
        skillId: guitar.id!,
        practicedAt: DateTime(2026, 12, 8, 10, 0),
        durationMinutes: 35,
        notes: 'Morning scales',
        rating: 5,
      );

      var timerTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: DashboardScreen(
            controller: controller,
            timerController: timerController,
            onNavigateToTimer: () => timerTapped = true,
          ),
        ),
      );

      expect(find.text('35m'), findsWidgets);
      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.text('Current Focus'), findsOneWidget);
      expect(find.text('2 days best'), findsOneWidget);
      expect(find.text('Morning scales'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('dashboard_quick_timer_button')));
      await tester.pump();
      expect(timerTapped, isTrue);
      expect(timerController.skillId, guitar.id);
    });

    testWidgets('shows target check icon and empty recent sessions copy when skill has 0 sessions', (tester) async {
      final piano = await controller.addSkill(
        name: 'Piano',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'piano',
        dailyTargetMinutes: 20,
        weeklyTargetMinutes: 100,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: DashboardScreen(
            controller: controller,
            timerController: timerController,
          ),
        ),
      );

      expect(
        find.text('No sessions logged yet. Tap Quick Log or Quick Timer to start.'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.check_circle_rounded), findsNothing);

      await controller.logSession(
        skillId: piano.id!,
        practicedAt: DateTime(2026, 12, 8, 9, 0),
        durationMinutes: 25,
        rating: 5,
      );
      await tester.pump();

      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.text('1 / 1'), findsOneWidget);
    });
  });
}
