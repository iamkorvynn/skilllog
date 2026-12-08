import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'data/database_helper.dart';
import 'screens/home_shell.dart';
import 'services/flutter_notification_adapter.dart';
import 'services/timezone_helper.dart';
import 'state/skill_log_controller.dart';
import 'state/timer_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  TimezoneHelper.initializeLocalTimeZone();
  runApp(const SkillLogApp());
}

/// Root SkillLog application widget.
class SkillLogApp extends StatefulWidget {
  const SkillLogApp({
    super.key,
    this.controller,
    this.timerController,
  });

  final SkillLogController? controller;
  final TimerController? timerController;

  @override
  State<SkillLogApp> createState() => _SkillLogAppState();
}

class _SkillLogAppState extends State<SkillLogApp> {
  late final SkillLogController _controller;
  late final TimerController _timerController;
  late final bool _ownsController;
  late final bool _ownsTimer;
  DatabaseHelper? _ownedDbHelper;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _ownsTimer = widget.timerController == null;

    if (widget.controller != null) {
      _controller = widget.controller!;
    } else {
      final dbHelper = DatabaseHelper();
      _ownedDbHelper = dbHelper;
      _controller = SkillLogController(
        dbHelper: dbHelper,
        notificationAdapter: FlutterNotificationAdapter(),
      );
    }

    _timerController = widget.timerController ?? TimerController();

    if (!_controller.isInitialized) {
      _controller.initialize();
    }
  }

  @override
  void dispose() {
    if (_ownsTimer) {
      _timerController.dispose();
    }
    if (_ownsController) {
      _controller.dispose();
      _ownedDbHelper?.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'SkillLog',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _controller.settings.themeMode,
          home: _controller.isInitialized
              ? HomeShell(
                  controller: _controller,
                  timerController: _timerController,
                )
              : const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                ),
        );
      },
    );
  }
}
