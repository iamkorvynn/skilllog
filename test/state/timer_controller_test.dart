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
  });
}
