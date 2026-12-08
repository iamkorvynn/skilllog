import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/state/timer_controller.dart';

void main() {
  group('TimerController', () {
    test('accumulates elapsed time while running and freezes on pause', () {
      var now = DateTime(2026, 12, 8, 10, 0, 0);
      final timer = TimerController(clock: () => now);
      addTearDown(timer.dispose);

      expect(timer.isIdle, isTrue);
      expect(timer.elapsed, Duration.zero);

      timer.start(skillId: 1);
      expect(timer.isRunning, isTrue);

      now = now.add(const Duration(seconds: 75));
      expect(timer.elapsed, const Duration(seconds: 75));

      timer.pause();
      expect(timer.isPaused, isTrue);
      expect(timer.elapsed, const Duration(seconds: 75));

      // Time passes while paused -> elapsed stays frozen!
      now = now.add(const Duration(minutes: 10));
      expect(timer.elapsed, const Duration(seconds: 75));

      timer.resume();
      expect(timer.isRunning, isTrue);
      now = now.add(const Duration(seconds: 50));
      expect(timer.elapsed, const Duration(seconds: 125));
      expect(timer.roundedSaveMinutes, 2);
    });

    test('stopAndGetMinutes rounds down with minimum 1 minute', () {
      var now = DateTime(2026, 12, 8, 10, 0, 0);
      final timer = TimerController(clock: () => now);
      addTearDown(timer.dispose);

      timer.start(skillId: 3);
      now = now.add(const Duration(seconds: 25));
      expect(timer.stopAndGetMinutes(), 1);
      expect(timer.isPaused, isTrue);

      timer.reset();
      expect(timer.isIdle, isTrue);
      expect(timer.elapsed, Duration.zero);
    });

    test('selectSkill notifies only when changed and no-op state guards hold', () {
      var now = DateTime(2026, 12, 8, 10, 0, 0);
      final timer = TimerController(clock: () => now);
      addTearDown(timer.dispose);

      var notifications = 0;
      timer.addListener(() => notifications++);

      timer.selectSkill(5);
      timer.selectSkill(5);
      expect(timer.skillId, 5);
      expect(notifications, 1);

      // Pause/resume no-op when idle
      timer.pause();
      timer.resume();
      expect(timer.isIdle, isTrue);
      expect(notifications, 1);

      // Start twice does not reset or double-notify
      timer.start();
      now = now.add(const Duration(seconds: 15));
      timer.start();
      expect(timer.elapsed, const Duration(seconds: 15));
    });

    test('guards against negative clock skew and exposes hasElapsedTime', () {
      var now = DateTime(2026, 12, 8, 10, 0, 0);
      final timer = TimerController(clock: () => now);
      addTearDown(timer.dispose);

      expect(timer.hasElapsedTime, isFalse);
      timer.start(skillId: 1);
      now = now.subtract(const Duration(seconds: 5));
      expect(timer.elapsed, Duration.zero);
      expect(timer.hasElapsedTime, isFalse);

      now = DateTime(2026, 12, 8, 10, 1, 0);
      expect(timer.hasElapsedTime, isTrue);
      expect(timer.stopAndGetMinutes(), 1);
      // Calling stopAndGetMinutes while paused keeps elapsed intact
      expect(timer.stopAndGetMinutes(), 1);
    });
  });
}
