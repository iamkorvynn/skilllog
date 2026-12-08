import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/models/practice_session.dart';
import 'package:skilllog/screens/log_session_screen.dart';
import 'package:skilllog/services/notification_adapter.dart';
import 'package:skilllog/state/skill_log_controller.dart';
import '../helpers/test_db_helper.dart';

void main() {
  group('LogSessionScreen', () {
    late DatabaseHelper dbHelper;
    late SkillLogController controller;

    setUp(() async {
      dbHelper = await createTestDatabaseHelper();
      controller = SkillLogController(
        dbHelper: dbHelper,
        notificationAdapter: FakeNotificationAdapter(),
        clock: () => DateTime(2026, 12, 8, 14, 0),
      );
      await controller.initialize();
    });

    tearDown(() async {
      controller.dispose();
      await dbHelper.close();
    });

    testWidgets('rejects 0 or negative duration minutes', (tester) async {
      final skill = await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: LogSessionScreen(
            controller: controller,
            initialSkillId: skill.id,
          ),
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey('session_duration_field')),
        '0',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('save_session_button')),
      );
      await tester.tap(find.byKey(const ValueKey('save_session_button')));
      await tester.pump();

      expect(find.text('Duration must be at least 1 minute'), findsOneWidget);
      expect(controller.sessions, isEmpty);
    });

    testWidgets('logs manual session with quick duration chip, rating, and notes', (tester) async {
      final skill = await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: LogSessionScreen(
            controller: controller,
            initialSkillId: skill.id,
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('quick_min_45')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('rating_star_5')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const ValueKey('session_notes_field')),
        'Barre chord transitions',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('save_session_button')),
      );
      await tester.tap(find.byKey(const ValueKey('save_session_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.sessions.length, 1);
      final saved = controller.sessions.first;
      expect(saved.durationMinutes, 45);
      expect(saved.rating, 5);
      expect(saved.notes, 'Barre chord transitions');
      expect(saved.source, SessionSource.manual);
    });

    testWidgets('edits and deletes an existing session', (tester) async {
      final skill = await controller.addSkill(
        name: 'Coding',
        category: 'Coding',
        colorValue: 0xFF14B8A6,
        iconKey: 'code',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );
      final session = await controller.logSession(
        skillId: skill.id!,
        practicedAt: DateTime(2026, 12, 8, 11, 0),
        durationMinutes: 20,
        notes: 'Initial note',
        rating: 3,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: LogSessionScreen(
            controller: controller,
            existingSession: session,
          ),
        ),
      );

      expect(find.text('Edit Session'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('delete_session_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.text('Delete session?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.sessions, isEmpty);
    });

    testWidgets('shows empty helper text when no skills exist yet', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: LogSessionScreen(controller: controller)),
      );

      expect(
        find.text('Create a skill first before logging a practice session.'),
        findsOneWidget,
      );
    });

    testWidgets('updates existing session duration, rating, and notes', (tester) async {
      final skill = await controller.addSkill(
        name: 'Piano',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'piano',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );
      final session = await controller.logSession(
        skillId: skill.id!,
        practicedAt: DateTime(2026, 12, 8, 10, 0),
        durationMinutes: 15,
        notes: 'Scales',
        rating: 2,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: LogSessionScreen(
            controller: controller,
            existingSession: session,
          ),
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey('session_duration_field')),
        '50',
      );
      await tester.tap(find.byKey(const ValueKey('rating_star_5')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const ValueKey('session_notes_field')),
        'Full repertoire run',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('save_session_button')),
      );
      await tester.tap(find.byKey(const ValueKey('save_session_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final updated = controller.sessions.single;
      expect(updated.durationMinutes, 50);
      expect(updated.rating, 5);
      expect(updated.notes, 'Full repertoire run');
    });

    testWidgets('quick duration chips 15m, 30m, 60m populate duration field', (tester) async {
      final skill = await controller.addSkill(
        name: 'Coding',
        category: 'Coding',
        colorValue: 0xFF14B8A6,
        iconKey: 'code',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: LogSessionScreen(
            controller: controller,
            initialSkillId: skill.id,
          ),
        ),
      );

      for (final mins in [15, 30, 60]) {
        await tester.tap(find.byKey(ValueKey('quick_min_$mins')));
        await tester.pump();
        final field = tester.widget<TextFormField>(
          find.byKey(const ValueKey('session_duration_field')),
        );
        expect(field.controller?.text, mins.toString());
      }
    });
  });
}
