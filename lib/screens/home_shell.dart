import 'package:material_ui/material_ui.dart';

import '../state/skill_log_controller.dart';
import '../state/timer_controller.dart';
import 'add_edit_skill_screen.dart';
import 'dashboard_screen.dart';
import 'settings_screen.dart';
import 'skills_list_screen.dart';
import 'stats_screen.dart';
import 'timer_screen.dart';

/// Root Material 3 navigation shell hosting the 5 primary SkillLog screens.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.controller,
    required this.timerController,
  });

  final SkillLogController controller;
  final TimerController timerController;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  void _openTab(int index) {
    setState(() => _selectedIndex = index);
  }

  Future<void> _openAddSkill() async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => AddEditSkillScreen(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      DashboardScreen(
        controller: widget.controller,
        timerController: widget.timerController,
        onNavigateToTimer: () => _openTab(2),
        onNavigateToSkills: () => _openTab(1),
      ),
      SkillsListScreen(
        controller: widget.controller,
        timerController: widget.timerController,
      ),
      TimerScreen(
        controller: widget.controller,
        timerController: widget.timerController,
        onAddSkillRequested: _openAddSkill,
      ),
      StatsScreen(controller: widget.controller),
      SettingsScreen(controller: widget.controller),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: widget.timerController,
        builder: (context, _) {
          final timerActive =
              widget.timerController.isRunning ||
              widget.timerController.isPaused;
          return NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _openTab,
            destinations: <NavigationDestination>[
              const NavigationDestination(
                key: ValueKey('nav_dashboard'),
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard_rounded),
                label: 'Dashboard',
              ),
              const NavigationDestination(
                key: ValueKey('nav_skills'),
                icon: Icon(Icons.layers_outlined),
                selectedIcon: Icon(Icons.layers_rounded),
                label: 'Skills',
              ),
              NavigationDestination(
                key: ValueKey('nav_timer'),
                icon: Badge(
                  isLabelVisible: timerActive,
                  child: const Icon(Icons.timer_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: timerActive,
                  child: const Icon(Icons.timer_rounded),
                ),
                label: 'Timer',
              ),
              const NavigationDestination(
                key: ValueKey('nav_stats'),
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart_rounded),
                label: 'Stats',
              ),
              const NavigationDestination(
                key: ValueKey('nav_settings'),
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings_rounded),
                label: 'Settings',
              ),
            ],
          );
        },
      ),
    );
  }
}
