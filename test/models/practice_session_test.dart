import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/models/practice_session.dart';

void main() {
  group('PracticeSession model', () {
    const sample = PracticeSession(
      id: 10,
      skillId: 2,
      practicedAtMs: 1700000100000,
      durationMinutes: 40,
      notes: 'Focused arpeggios',
      rating: 5,
      source: SessionSource.timer,
      createdAtMs: 1700000105000,
    );

    test('toMap and fromMap round-trip all fields', () {
      final map = sample.toMap();
      final restored = PracticeSession.fromMap(map);
      expect(restored, sample);
      expect(restored.source, SessionSource.timer);
    });

    test('SessionSource.fromStorage defaults to manual for unknown values', () {
      expect(SessionSource.fromStorage('timer'), SessionSource.timer);
      expect(SessionSource.fromStorage('manual'), SessionSource.manual);
      expect(SessionSource.fromStorage('other'), SessionSource.manual);
      expect(SessionSource.fromStorage(null), SessionSource.manual);
    });

    test('copyWith updates duration, notes, and rating', () {
      final updated = sample.copyWith(
        durationMinutes: 55,
        notes: 'Added metronome drills',
        rating: 4,
      );
      expect(updated.durationMinutes, 55);
      expect(updated.notes, 'Added metronome drills');
      expect(updated.rating, 4);
      expect(updated.skillId, 2);
    });
  });
}
