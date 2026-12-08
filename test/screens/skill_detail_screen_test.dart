import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/screens/skill_detail_screen.dart';
import 'package:skilllog/services/notification_adapter.dart';
import 'package:skilllog/state/skill_log_controller.dart';
import 'package:skilllog/state/timer_controller.dart';
import '../helpers/test_db_helper.dart';

void main() {
  group('SkillDetailScreen', () {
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

    testWidgets('displays streaks, targets, stats, and recomputes on session delete', (tester) async {
      final skill = await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
        notes: 'Practice scales daily',
      );

      await controller.logSession(
        skillId: skill.id!,
        practicedAt: DateTime(2026, 12, 7, 18, 0),
        durationMinutes: 20,
        notes: 'Chord shapes',
        rating: 4,
      );
      await controller.logSession(
        skillId: skill.id!,
        practicedAt: DateTime(2026, 12, 8, 10, 0),
        durationMinutes: 40,
        notes: 'Arpeggios',
        rating: 5,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SkillDetailScreen(
            controller: controller,
            timerController: timerController,
            skillId: skill.id!,
          ),
        ),
      );

      expect(find.text('Guitar'), findsWidgets);
      expect(find.text('2 days current'), findsOneWidget);
      expect(find.text('2 days best'), findsOneWidget);
      expect(find.text('1h'), findsOneWidget); // Total 60m
      expect(find.text('Sessions (2)'), findsOneWidget);

      // Search notes inside skill detail
      await tester.enterText(
        find.byKey(const ValueKey('detail_session_search')),
        'arpeggio',
      );
      await tester.pump();
      expect(find.text('Arpeggios'), findsOneWidget);
      expect(find.text('Chord shapes'), findsNothing);

      // Clear search and delete one session -> streak drops from 2 to 1
      await tester.enterText(
        find.byKey(const ValueKey('detail_session_search')),
        '',
      );
      await tester.pump();

      await tester.ensureVisible(find.byTooltip('Delete session').first);
      await tester.tap(find.byTooltip('Delete session').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.text('Sessions (1)'), findsOneWidget);
      expect(find.text('20m'), findsWidgets);
    });

    testWidgets('deletes skill and cascades sessions after confirmation', (tester) async {
      final skill = await controller.addSkill(
        name: 'Rust',
        category: 'Coding',
        colorValue: 0xFF14B8A6,
        iconKey: 'code',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );
      await controller.logSession(
        skillId: skill.id!,
        practicedAt: DateTime(2026, 12, 8, 10, 0),
        durationMinutes: 30,
        rating: 4,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SkillDetailScreen(
            controller: controller,
            timerController: timerController,
            skillId: skill.id!,
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('delete_skill_action')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Delete Rust?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      expect(controller.skills, isEmpty);
      expect(controller.sessions, isEmpty);
    });

    testWidgets('toggles focus state and shows Goal Met and average rating', (tester) async {
      final skill = await controller.addSkill(
        name: 'Piano',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'piano',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 30,
      );
      await controller.logSession(
        skillId: skill.id!,
        practicedAt: DateTime(2026, 12, 8, 9, 0),
        durationMinutes: 35,
        rating: 5,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SkillDetailScreen(
            controller: controller,
            timerController: timerController,
            skillId: skill.id!,
          ),
        ),
      );

      expect(find.text('Avg 5.0'), findsOneWidget);
      expect(find.text('Goal Met'), findsNWidgets(2));
      expect(find.text('Set Focus'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('detail_focus_toggle')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.focusSkill?.id, skill.id);
      expect(find.text('Focus'), findsOneWidget);
    });

    testWidgets('shows not-found view when skillId does not exist', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SkillDetailScreen(
            controller: controller,
            timerController: timerController,
            skillId: 9999,
          ),
        ),
      );

      expect(find.text('Skill not found'), findsOneWidget);
    });
  });
}
