import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/screens/settings_screen.dart';
import 'package:skilllog/services/notification_adapter.dart';
import 'package:skilllog/state/skill_log_controller.dart';
import '../helpers/test_db_helper.dart';

void main() {
  group('SettingsScreen', () {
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

    testWidgets('toggles global reminder and clears all data with confirmation', (tester) async {
      final skill = await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );
      await controller.logSession(
        skillId: skill.id!,
        practicedAt: DateTime(2026, 12, 8, 10, 0),
        durationMinutes: 25,
        rating: 4,
      );

      await tester.pumpWidget(
        MaterialApp(home: SettingsScreen(controller: controller)),
      );

      await tester.tap(
        find.byKey(const ValueKey('settings_global_reminder_switch')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.settings.globalReminderEnabled, isTrue);

      await tester.ensureVisible(
        find.byKey(const ValueKey('settings_clear_all_button')),
      );
      await tester.tap(find.byKey(const ValueKey('settings_clear_all_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Clear all data?'), findsOneWidget);
      await tester.tap(find.text('Clear Everything'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(controller.skills, isEmpty);
      expect(controller.sessions, isEmpty);
      expect(controller.settings.globalReminderEnabled, isFalse);
    });
  });
}
