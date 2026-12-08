import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skilllog/data/database_helper.dart';
import 'package:skilllog/main.dart';
import 'package:skilllog/models/app_settings.dart';
import 'package:skilllog/screens/sessions_screen.dart';
import 'package:skilllog/services/notification_adapter.dart';
import 'package:skilllog/state/skill_log_controller.dart';
import 'package:skilllog/state/timer_controller.dart';
import '../helpers/test_db_helper.dart';

void main() {
  group('End-to-end SkillLog integration flows', () {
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
      timerController = TimerController(clock: () => DateTime(2026, 12, 8, 15, 0));
      await controller.initialize();
    });

    tearDown(() async {
      timerController.dispose();
      controller.dispose();
      await dbHelper.close();
    });

    testWidgets('empty dashboard CTA navigates to AddEditSkillScreen and creates skill', (tester) async {
      await tester.pumpWidget(
        SkillLogApp(controller: controller, timerController: timerController),
      );

      await tester.tap(find.text('Add Your First Skill'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.enterText(find.byKey(const ValueKey('skill_name_field')), 'Guitar');
      await tester.tap(find.byKey(const ValueKey('save_skill_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(controller.skills.single.name, 'Guitar');
      expect(find.text('Today\'s Practice'), findsOneWidget);
    });

    testWidgets('Dashboard Quick Timer switches to Timer tab with focus skill preselected', (tester) async {
      final skill = await controller.addSkill(
        name: 'Piano',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'piano',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
        isFocus: true,
      );

      await tester.pumpWidget(
        SkillLogApp(controller: controller, timerController: timerController),
      );

      await tester.tap(find.byKey(const ValueKey('dashboard_quick_timer_button')));
      await tester.pump();
      expect(timerController.skillId, skill.id);
      expect(find.text('Practice Timer'), findsOneWidget);
    });

    testWidgets('Dashboard Quick Log saves session and updates Dashboard KPIs', (tester) async {
      await controller.addSkill(
        name: 'Rust',
        category: 'Coding',
        colorValue: 0xFF14B8A6,
        iconKey: 'code',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
        isFocus: true,
      );

      await tester.pumpWidget(
        SkillLogApp(controller: controller, timerController: timerController),
      );

      await tester.tap(find.byKey(const ValueKey('dashboard_quick_log_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byKey(const ValueKey('quick_min_30')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const ValueKey('save_session_button')));
      await tester.tap(find.byKey(const ValueKey('save_session_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(controller.sessions.length, 1);
      expect(find.text('1 / 1'), findsOneWidget);
    });

    testWidgets('Skills tab opens SkillDetailScreen on tap and edits skill', (tester) async {
      await controller.addSkill(
        name: 'Spanish',
        category: 'Language',
        colorValue: 0xFF14B8A6,
        iconKey: 'translate',
        dailyTargetMinutes: 20,
        weeklyTargetMinutes: 100,
      );

      await tester.pumpWidget(
        SkillLogApp(controller: controller, timerController: timerController),
      );

      await tester.tap(find.byKey(const ValueKey('nav_skills')));
      await tester.pump();
      await tester.tap(find.text('Spanish'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const ValueKey('detail_focus_toggle')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('edit_skill_action')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.enterText(find.byKey(const ValueKey('skill_name_field')), 'Castilian');
      await tester.tap(find.byKey(const ValueKey('save_skill_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(controller.skills.single.name, 'Castilian');
    });

    testWidgets('Dashboard search icon opens SessionsScreen and filters by note', (tester) async {
      final s = await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );
      await controller.logSession(
        skillId: s.id!,
        practicedAt: DateTime(2026, 12, 8, 9, 0),
        durationMinutes: 20,
        notes: 'Sweep picking',
        rating: 4,
      );
      await controller.logSession(
        skillId: s.id!,
        practicedAt: DateTime(2026, 12, 8, 11, 0),
        durationMinutes: 15,
        notes: 'Chord voicings',
        rating: 4,
      );

      await tester.pumpWidget(
        SkillLogApp(controller: controller, timerController: timerController),
      );

      await tester.tap(find.byKey(const ValueKey('dashboard_search_sessions_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Practice Sessions'), findsOneWidget);
      final inSessions = find.byType(SessionsScreen);
      expect(
        find.descendant(of: inSessions, matching: find.text('Sweep picking')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: inSessions, matching: find.text('Chord voicings')),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const ValueKey('sessions_note_search')),
        'Sweep',
      );
      await tester.pump();

      expect(
        find.descendant(of: inSessions, matching: find.text('Sweep picking')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: inSessions, matching: find.text('Chord voicings')),
        findsNothing,
      );
    });

    testWidgets('Stats tab updates immediately when a session is logged', (tester) async {
      final s = await controller.addSkill(
        name: 'Fitness',
        category: 'Fitness',
        colorValue: 0xFF10B981,
        iconKey: 'fitness',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );

      await tester.pumpWidget(
        SkillLogApp(controller: controller, timerController: timerController),
      );

      await tester.tap(find.byKey(const ValueKey('nav_stats')));
      await tester.pump();
      expect(find.text('No practice data yet'), findsOneWidget);

      await controller.logSession(
        skillId: s.id!,
        practicedAt: DateTime(2026, 12, 8, 10, 0),
        durationMinutes: 45,
        rating: 5,
      );
      await tester.pump();
      expect(find.text('Total Practice'), findsOneWidget);
      expect(find.text('45m'), findsWidgets);
    });

    testWidgets('Settings theme switch updates SkillLogApp MaterialApp themeMode', (tester) async {
      await tester.pumpWidget(
        SkillLogApp(controller: controller, timerController: timerController),
      );

      var app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);

      await controller.updateSettings(const AppSettings(themeMode: ThemeMode.light));
      await tester.pump();

      app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.light);
    });

    testWidgets('Clear All Data in Settings returns Dashboard to empty Day 1 state', (tester) async {
      final s = await controller.addSkill(
        name: 'Drawing',
        category: 'Design',
        colorValue: 0xFFEC4899,
        iconKey: 'brush',
        dailyTargetMinutes: 20,
        weeklyTargetMinutes: 100,
      );
      await controller.logSession(
        skillId: s.id!,
        practicedAt: DateTime(2026, 12, 8, 9, 0),
        durationMinutes: 25,
        rating: 4,
      );

      await tester.pumpWidget(
        SkillLogApp(controller: controller, timerController: timerController),
      );

      await tester.tap(find.byKey(const ValueKey('nav_settings')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const ValueKey('settings_clear_all_button')));
      await tester.tap(find.byKey(const ValueKey('settings_clear_all_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('Clear Everything'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.byKey(const ValueKey('nav_dashboard')));
      await tester.pump();
      expect(find.text('Ready for Day 1'), findsOneWidget);
    });

    testWidgets('Timer tab Add Skill empty CTA opens AddEditSkillScreen', (tester) async {
      await tester.pumpWidget(
        SkillLogApp(controller: controller, timerController: timerController),
      );

      await tester.tap(find.byKey(const ValueKey('nav_timer')));
      await tester.pump();
      await tester.tap(find.text('Add Skill'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const ValueKey('skill_name_field')), findsOneWidget);
    });

    testWidgets('Deleting a skill from SkillDetailScreen updates Dashboard and Skills list', (tester) async {
      await controller.addSkill(
        name: 'Violin',
        category: 'Music',
        colorValue: 0xFF8B5CF6,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );

      await tester.pumpWidget(
        SkillLogApp(controller: controller, timerController: timerController),
      );

      await tester.tap(find.byKey(const ValueKey('nav_skills')));
      await tester.pump();
      await tester.tap(find.text('Violin'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byKey(const ValueKey('delete_skill_action')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('No skills tracked yet'), findsOneWidget);
    });

    testWidgets('SkillLogApp shows loading indicator before controller initialization completes', (tester) async {
      final uninitDb = await createTestDatabaseHelper();
      final uninitController = SkillLogController(
        dbHelper: uninitDb,
        notificationAdapter: FakeNotificationAdapter(),
      );
      addTearDown(() async {
        uninitController.dispose();
        await uninitDb.close();
      });

      await tester.pumpWidget(
        SkillLogApp(
          controller: uninitController,
          timerController: timerController,
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('Skills tab All Skills link from Dashboard switches to Skills tab', (tester) async {
      await controller.addSkill(
        name: 'Go',
        category: 'Coding',
        colorValue: 0xFF14B8A6,
        iconKey: 'terminal',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );

      await tester.pumpWidget(
        SkillLogApp(controller: controller, timerController: timerController),
      );

      await tester.ensureVisible(find.text('All Skills'));
      await tester.tap(find.text('All Skills'));
      await tester.pump();
      expect(find.byKey(const ValueKey('add_skill_fab')), findsOneWidget);
    });

    testWidgets('Stats tab search CTA opens SessionsScreen', (tester) async {
      final s = await controller.addSkill(
        name: 'Writing',
        category: 'Other',
        colorValue: 0xFFF59E0B,
        iconKey: 'edit',
        dailyTargetMinutes: 20,
        weeklyTargetMinutes: 100,
      );
      await controller.logSession(
        skillId: s.id!,
        practicedAt: DateTime(2026, 12, 8, 10, 0),
        durationMinutes: 25,
        rating: 4,
      );

      await tester.pumpWidget(
        SkillLogApp(controller: controller, timerController: timerController),
      );

      await tester.tap(find.byKey(const ValueKey('nav_stats')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const ValueKey('stats_search_sessions_cta')));
      await tester.tap(find.byKey(const ValueKey('stats_search_sessions_cta')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Practice Sessions'), findsOneWidget);
    });

    testWidgets('Editing session in SessionsScreen updates Dashboard today total', (tester) async {
      final s = await controller.addSkill(
        name: 'Bass',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );
      await controller.logSession(
        skillId: s.id!,
        practicedAt: DateTime(2026, 12, 8, 10, 0),
        durationMinutes: 15,
        rating: 4,
      );

      await tester.pumpWidget(
        SkillLogApp(controller: controller, timerController: timerController),
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey('view_all_sessions_button')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('view_all_sessions_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(
        find.descendant(
          of: find.byType(SessionsScreen),
          matching: find.byTooltip('Edit session'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.enterText(find.byKey(const ValueKey('session_duration_field')), '45');
      await tester.ensureVisible(find.byKey(const ValueKey('save_session_button')));
      await tester.tap(find.byKey(const ValueKey('save_session_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(controller.dashboardSummary.todayTotalMinutes, 45);
      await tester.tap(
        find.descendant(
          of: find.byType(SessionsScreen),
          matching: find.byTooltip('Back'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('dashboard_today_minutes'))).data,
        '45m',
      );
    });

    testWidgets('TimerController preserves state while user switches across all 5 tabs', (tester) async {
      await controller.addSkill(
        name: 'Guitar',
        category: 'Music',
        colorValue: 0xFFF59E0B,
        iconKey: 'music_note',
        dailyTargetMinutes: 30,
        weeklyTargetMinutes: 150,
      );

      await tester.pumpWidget(
        SkillLogApp(controller: controller, timerController: timerController),
      );

      await tester.tap(find.byKey(const ValueKey('nav_timer')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('timer_start_button')));
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('nav_stats')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('nav_settings')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('nav_timer')));
      await tester.pump();

      expect(find.text('PRACTISING'), findsOneWidget);
      timerController.reset();
    });
  });
}
