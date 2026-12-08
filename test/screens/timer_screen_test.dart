import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/screens/timer_screen.dart';
import 'package:skilllog/services/notification_adapter.dart';
import 'package:skilllog/state/skill_log_controller.dart';
import 'package:skilllog/state/timer_controller.dart';
import '../helpers/test_db_helper.dart';

void main() {
  group('TimerScreen', () {
    late DatabaseHelper dbHelper;
    late SkillLogController controller;

    setUp(() async {
      dbHelper = await createTestDatabaseHelper();
      controller = SkillLogController(
        dbHelper: dbHelper,
        notificationAdapter: FakeNotificationAdapter(),
        clock: () => DateTime(2026, 12, 8, 12, 0),
      );
      await controller.initialize();
    });

    tearDown(() async {
      controller.dispose();
      await dbHelper.close();
    });

    testWidgets('shows empty state when no skills exist', (tester) async {
      final timer = TimerController();
      addTearDown(timer.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: TimerScreen(
            controller: controller,
            timerController: timer,
          ),
        ),
      );

      expect(find.text('No skills to time yet'), findsOneWidget);
    });

    testWidgets('start, pause, resume, rebuild preserves time, and stop+save logs session', (tester) async {
      var now = DateTime(2026, 12, 8, 12, 0, 0);
      final timer = TimerController(clock: () => now);
      addTearDown(timer.dispose);

      await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TimerScreen(
            controller: controller,
            timerController: timer,
          ),
        ),
      );

      expect(find.text('00:00'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('timer_start_button')));
      await tester.pump();
      expect(find.text('PRACTISING'), findsOneWidget);

      now = now.add(const Duration(seconds: 65));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('01:05'), findsOneWidget);

      // Pause freezes elapsed time
      await tester.tap(find.byKey(const ValueKey('timer_pause_resume_button')));
      await tester.pump();
      expect(find.text('PAUSED'), findsOneWidget);
      now = now.add(const Duration(seconds: 30));
      await tester.pump();
      expect(find.text('01:05'), findsOneWidget);

      // Rebuild does not reset timer
      await tester.pumpWidget(
        MaterialApp(
          home: TimerScreen(
            controller: controller,
            timerController: timer,
          ),
        ),
      );
      expect(find.text('01:05'), findsOneWidget);

      // Resume continues without losing time
      await tester.tap(find.byKey(const ValueKey('timer_pause_resume_button')));
      await tester.pump();
      now = now.add(const Duration(seconds: 60));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('02:05'), findsOneWidget);

      // Stop & Save opens sheet and saves 2 minutes
      await tester.tap(find.byKey(const ValueKey('timer_stop_save_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.enterText(
        find.byKey(const ValueKey('timer_save_notes_field')),
        'Timer scale run',
      );
      await tester.tap(find.byKey(const ValueKey('confirm_timer_save_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(controller.sessions.length, 1);
      expect(controller.sessions.first.durationMinutes, 2);
      expect(controller.sessions.first.source, SessionSource.timer);
      expect(controller.sessions.first.notes, 'Timer scale run');
      expect(timer.isIdle, isTrue);
    });

    testWidgets('Keep Timing cancels bottom sheet without resetting or saving', (tester) async {
      var now = DateTime(2026, 12, 8, 12, 0, 0);
      final timer = TimerController(clock: () => now);
      addTearDown(timer.dispose);

      await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TimerScreen(controller: controller, timerController: timer),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('timer_start_button')));
      await tester.pump();
      now = now.add(const Duration(seconds: 90));
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.byKey(const ValueKey('timer_stop_save_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byKey(const ValueKey('keep_timing_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(controller.sessions, isEmpty);
      expect(timer.isPaused, isTrue);
      expect(find.text('01:30'), findsOneWidget);
    });

    testWidgets('Reset Timer clears elapsed and shows Daily goal reached label at target', (tester) async {
      var now = DateTime(2026, 12, 8, 12, 0, 0);
      final timer = TimerController(clock: () => now);
      addTearDown(timer.dispose);

      await controller.addSkill(
        name: 'Reading',
        category: 'Other',
        colorValue: 0xFF14B8A6,
        iconKey: 'book',
        dailyTargetMinutes: 10,
        weeklyTargetMinutes: 70,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TimerScreen(controller: controller, timerController: timer),
        ),
      );

      expect(find.byKey(const ValueKey('timer_goal_reached_label')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('timer_start_button')));
      await tester.pump();

      now = now.add(const Duration(minutes: 10));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Daily goal reached!'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('timer_reset_button')));
      await tester.pump();
      expect(timer.isIdle, isTrue);
      expect(find.text('00:00'), findsOneWidget);
      expect(find.byKey(const ValueKey('timer_goal_reached_label')), findsNothing);
    });
  });
}
