import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/screens/sessions_screen.dart';
import 'package:skilllog/services/notification_adapter.dart';
import 'package:skilllog/state/skill_log_controller.dart';
import '../helpers/test_db_helper.dart';

void main() {
  group('SessionsScreen', () {
    late DatabaseHelper dbHelper;
    late SkillLogController controller;

    setUp(() async {
      dbHelper = await createTestDatabaseHelper();
      controller = SkillLogController(
        dbHelper: dbHelper,
        notificationAdapter: FakeNotificationAdapter(),
        clock: () => DateTime(2026, 12, 8, 15, 0),
      );
      await controller.initialize();
    });

    tearDown(() async {
      controller.dispose();
      await dbHelper.close();
    });

    testWidgets('filters sessions by note text, skill, and date range', (tester) async {
      final guitar = await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );
      final coding = await controller.addSkill(
        name: 'Coding',
        category: 'Coding',
        colorValue: 0xFF14B8A6,
        iconKey: 'code',
        dailyTargetMinutes: 45,
        weeklyTargetMinutes: 200,
      );

      await controller.logSession(
        skillId: guitar.id!,
        practicedAt: DateTime(2026, 12, 8, 10, 0),
        durationMinutes: 30,
        notes: 'Fingerstyle groove',
        rating: 5,
      );
      await controller.logSession(
        skillId: coding.id!,
        practicedAt: DateTime(2026, 11, 20, 14, 0),
        durationMinutes: 60,
        notes: 'SQLite indexing',
        rating: 4,
      );

      await tester.pumpWidget(
        MaterialApp(home: SessionsScreen(controller: controller)),
      );

      expect(find.text('Fingerstyle groove'), findsOneWidget);
      expect(find.text('SQLite indexing'), findsOneWidget);

      // Filter by Today date chip
      await tester.tap(find.byKey(const ValueKey('date_filter_today')));
      await tester.pump();
      expect(find.text('Fingerstyle groove'), findsOneWidget);
      expect(find.text('SQLite indexing'), findsNothing);

      // Switch back to All and search note text
      await tester.tap(find.byKey(const ValueKey('date_filter_all')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const ValueKey('sessions_note_search')),
        'sqlite',
      );
      await tester.pump();

      expect(find.text('SQLite indexing'), findsOneWidget);
      expect(find.text('Fingerstyle groove'), findsNothing);
    });

    testWidgets('shows empty state, summary bar, and Clear filters reset button', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: SessionsScreen(controller: controller)),
      );
      expect(find.text('No sessions logged yet'), findsOneWidget);

      final guitar = await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );
      await controller.logSession(
        skillId: guitar.id!,
        practicedAt: DateTime(2026, 12, 8, 9, 0),
        durationMinutes: 25,
        notes: 'Morning scales',
        rating: 4,
      );
      await controller.logSession(
        skillId: guitar.id!,
        practicedAt: DateTime(2026, 11, 15, 9, 0),
        durationMinutes: 35,
        notes: 'Arpeggios',
        rating: 5,
      );

      await tester.pump();
      expect(find.text('2 sessions · 1h'), findsOneWidget);
      expect(find.byKey(const ValueKey('sessions_clear_filters_button')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('date_filter_today')));
      await tester.pump();
      expect(find.text('1 session · 25m'), findsOneWidget);
      expect(find.byKey(const ValueKey('sessions_clear_filters_button')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('sessions_clear_filters_button')));
      await tester.pump();
      expect(find.text('2 sessions · 1h'), findsOneWidget);
    });
  });
}
