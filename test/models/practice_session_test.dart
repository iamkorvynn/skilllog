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

    test('equality and hashCode compare all fields', () {
      final copy = sample.copyWith();
      expect(copy, sample);
      expect(copy.hashCode, sample.hashCode);
      expect(sample.copyWith(source: SessionSource.manual), isNot(sample));
    });

    test('toMap omits null id and fromMap defaults null notes', () {
      const unsaved = PracticeSession(
        skillId: 1,
        practicedAtMs: 1000,
        durationMinutes: 15,
        rating: 3,
        createdAtMs: 1000,
      );
      expect(unsaved.toMap().containsKey('id'), isFalse);

      final fromNullNotes = PracticeSession.fromMap(<String, Object?>{
        'id': 3,
        'skill_id': 1,
        'practiced_at_ms': 1000,
        'duration_minutes': 15,
        'notes': null,
        'rating': 3,
        'source': 'manual',
        'created_at_ms': 1000,
      });
      expect(fromNullNotes.notes, '');
    });

    test('assertions reject zero duration and out-of-range ratings', () {
      expect(
        () => PracticeSession(
          skillId: 1,
          practicedAtMs: 1000,
          durationMinutes: 0,
          rating: 3,
          createdAtMs: 1000,
        ),
        throwsAssertionError,
      );
      expect(
        () => PracticeSession(
          skillId: 1,
          practicedAtMs: 1000,
          durationMinutes: 10,
          rating: 0,
          createdAtMs: 1000,
        ),
        throwsAssertionError,
      );
      expect(
        () => PracticeSession(
          skillId: 1,
          practicedAtMs: 1000,
          durationMinutes: 10,
          rating: 6,
          createdAtMs: 1000,
        ),
        throwsAssertionError,
      );
    });
  });
}
