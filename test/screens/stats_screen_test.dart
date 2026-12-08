import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/screens/stats_screen.dart';
import 'package:skilllog/services/notification_adapter.dart';
import 'package:skilllog/state/skill_log_controller.dart';
import '../helpers/test_db_helper.dart';

void main() {
  group('StatsScreen', () {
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

    testWidgets('shows empty state when no sessions exist', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: StatsScreen(controller: controller)),
      );
      expect(find.text('No practice data yet'), findsOneWidget);
    });

    testWidgets('renders global KPIs, best day, skill breakdown, 8 weeks, and monthly totals', (tester) async {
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
        practicedAt: DateTime(2026, 12, 7, 10, 0),
        durationMinutes: 40,
        rating: 4,
      );
      await controller.logSession(
        skillId: guitar.id!,
        practicedAt: DateTime(2026, 12, 8, 10, 0),
        durationMinutes: 60,
        rating: 5,
      );

      await tester.pumpWidget(
        MaterialApp(home: StatsScreen(controller: controller)),
      );

      expect(find.text('1h 40m'), findsWidgets); // Total practice, chart, monthly
      expect(find.text('2'), findsOneWidget); // Total sessions
      expect(find.text('50m'), findsOneWidget); // Avg session
      expect(find.text('2d'), findsOneWidget); // Longest streak
      expect(find.text('Best Practice Day'), findsOneWidget);
      expect(find.text('1h'), findsWidgets); // Best day Dec 8
      expect(find.text('Minutes by Skill'), findsOneWidget);
      expect(find.text('Last 8 Weeks'), findsOneWidget);
      expect(find.text('Monthly Totals'), findsOneWidget);
    });

    testWidgets('shows Open Session Log button when skills exist without sessions', (tester) async {
      await controller.addSkill(
        name: 'Spanish',
        category: 'Language',
        colorValue: 0xFF14B8A6,
        iconKey: 'translate',
        dailyTargetMinutes: 20,
        weeklyTargetMinutes: 100,
      );

      await tester.pumpWidget(
        MaterialApp(home: StatsScreen(controller: controller)),
      );

      expect(find.text('No practice data yet'), findsOneWidget);
      expect(find.text('Open Session Log'), findsOneWidget);
    });
  });
}
