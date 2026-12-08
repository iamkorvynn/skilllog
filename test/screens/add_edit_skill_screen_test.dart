import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/screens/add_edit_skill_screen.dart';
import 'package:skilllog/services/notification_adapter.dart';
import 'package:skilllog/state/skill_log_controller.dart';
import '../helpers/test_db_helper.dart';

void main() {
  group('AddEditSkillScreen', () {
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

    testWidgets('validates empty name and invalid off-screen targets on save', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: AddEditSkillScreen(controller: controller)),
      );

      await tester.enterText(
        find.byKey(const ValueKey('daily_target_field')),
        '-10',
      );
      await tester.tap(find.byKey(const ValueKey('save_skill_button')));
      await tester.pump();

      expect(find.text('Enter a skill name'), findsOneWidget);
      expect(find.text('Daily target must be 0 or greater'), findsOneWidget);
      expect(controller.skills, isEmpty);
    });

    testWidgets('creates skill with custom category, targets, focus, and notes', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: AddEditSkillScreen(controller: controller)),
      );

      await tester.enterText(
        find.byKey(const ValueKey('skill_name_field')),
        'Japanese',
      );
      await tester.tap(find.byKey(const ValueKey('custom_category_chip')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const ValueKey('custom_category_field')),
        'Kanji',
      );
      await tester.enterText(
        find.byKey(const ValueKey('daily_target_field')),
        '25',
      );
      await tester.enterText(
        find.byKey(const ValueKey('weekly_target_field')),
        '175',
      );
      await tester.enterText(
        find.byKey(const ValueKey('skill_notes_field')),
        'Anki + reading',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('focus_skill_switch')));
      await tester.tap(find.byKey(const ValueKey('focus_skill_switch')));
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('save_skill_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.skills.length, 1);
      final saved = controller.skills.first;
      expect(saved.name, 'Japanese');
      expect(saved.category, 'Kanji');
      expect(saved.dailyTargetMinutes, 25);
      expect(saved.weeklyTargetMinutes, 175);
      expect(saved.notes, 'Anki + reading');
      expect(saved.isFocus, isTrue);
    });

    testWidgets('edits existing skill and preserves updated fields', (tester) async {
      final existing = await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: AddEditSkillScreen(
            controller: controller,
            existingSkill: existing,
          ),
        ),
      );

      expect(find.text('Edit Skill'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('skill_name_field')),
        'Jazz Guitar',
      );
      await tester.tap(find.byKey(const ValueKey('save_skill_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.skills.single.name, 'Jazz Guitar');
    });

    testWidgets('validates empty custom category when Custom chip selected', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: AddEditSkillScreen(controller: controller)),
      );

      await tester.enterText(
        find.byKey(const ValueKey('skill_name_field')),
        'Woodcraft',
      );
      await tester.tap(find.byKey(const ValueKey('custom_category_chip')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('save_skill_button')));
      await tester.pump();

      expect(find.text('Select or enter a category'), findsOneWidget);
      expect(controller.skills, isEmpty);
    });

    testWidgets('selects preset category, color swatch, icon, and skill reminder switch', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: AddEditSkillScreen(controller: controller)),
      );

      await tester.enterText(
        find.byKey(const ValueKey('skill_name_field')),
        'Swimming',
      );
      await tester.tap(find.widgetWithText(ChoiceChip, 'Fitness'));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const ValueKey('icon_choice_fitness')));
      await tester.tap(find.byKey(const ValueKey('icon_choice_fitness')));
      await tester.pump();

      await tester.ensureVisible(find.byKey(const ValueKey('skill_reminder_switch')));
      await tester.tap(find.byKey(const ValueKey('skill_reminder_switch')));
      await tester.pump();
      expect(find.text('Using global (20:00)'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('save_skill_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.skills.single.category, 'Fitness');
      expect(controller.skills.single.iconKey, 'fitness');
      expect(controller.skills.single.reminderEnabled, isTrue);
    });

    testWidgets('loads existing custom category and allows editing weekly target to 0', (tester) async {
      final existing = await controller.addSkill(
        name: 'Chess',
        category: 'Board Games',
        colorValue: 0xFF3B82F6,
        iconKey: 'psychology',
        dailyTargetMinutes: 20,
        weeklyTargetMinutes: 140,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: AddEditSkillScreen(
            controller: controller,
            existingSkill: existing,
          ),
        ),
      );

      expect(find.text('Board Games'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('weekly_target_field')),
        '0',
      );
      await tester.tap(find.byKey(const ValueKey('save_skill_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.skills.single.weeklyTargetMinutes, 0);
      expect(controller.skills.single.category, 'Board Games');
    });
  });
}
