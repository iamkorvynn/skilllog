import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/validators.dart';

void main() {
  group('SkillValidators edge cases', () {
    test('validateSkillName rejects tab/newline only strings', () {
      expect(SkillValidators.validateSkillName('\t\n '), isNotNull);
    });

    test('validateSkillName accepts single-character and unicode names', () {
      expect(SkillValidators.validateSkillName('C'), isNull);
      expect(SkillValidators.validateSkillName('日本語 Kanji'), isNull);
    });

    test('validateSkillName rejects 61 non-space characters', () {
      expect(SkillValidators.validateSkillName('x' * 61), isNotNull);
      expect(SkillValidators.validateSkillName('x' * 60), isNull);
    });

    test('validateCategory accepts unicode and trims surrounding spaces', () {
      expect(SkillValidators.validateCategory('  Martial Arts  '), isNull);
      expect(SkillValidators.validateCategory('\n\t'), isNotNull);
    });

    test('validateCategory rejects 33 characters', () {
      expect(SkillValidators.validateCategory('k' * 33), isNotNull);
      expect(SkillValidators.validateCategory('k' * 32), isNull);
    });

    test('validateTargetMinutes includes custom label in error messages', () {
      expect(
        SkillValidators.validateTargetMinutes('', label: 'Weekly'),
        contains('Weekly'),
      );
      expect(
        SkillValidators.validateTargetMinutes('-1', label: 'Daily'),
        contains('Daily'),
      );
      expect(
        SkillValidators.validateTargetMinutes('20000', label: 'Weekly'),
        contains('Weekly'),
      );
    });

    test('validateTargetMinutes rejects decimals and accepts zero with whitespace', () {
      expect(SkillValidators.validateTargetMinutes('15.5', label: 'Daily'), isNotNull);
      expect(SkillValidators.validateTargetMinutes(' 0 ', label: 'Daily'), isNull);
      expect(SkillValidators.validateTargetMinutes(' 60 ', label: 'Daily'), isNull);
    });

    test('validateSessionDuration rejects zero, negative, and float strings', () {
      expect(SkillValidators.validateSessionDuration('0'), isNotNull);
      expect(SkillValidators.validateSessionDuration('-1'), isNotNull);
      expect(SkillValidators.validateSessionDuration('30.0'), isNotNull);
      expect(SkillValidators.validateSessionDuration('abc'), isNotNull);
    });

    test('validateSessionDuration accepts trimmed valid integers 1..1440', () {
      expect(SkillValidators.validateSessionDuration(' 1 '), isNull);
      expect(SkillValidators.validateSessionDuration(' 45 '), isNull);
      expect(SkillValidators.validateSessionDuration(' 1440 '), isNull);
    });

    test('validateSessionDuration rejects > 1440 minutes', () {
      expect(SkillValidators.validateSessionDuration('1441'), isNotNull);
      expect(SkillValidators.validateSessionDuration('9999'), isNotNull);
    });

    test('isValidRating returns true strictly for 1, 2, 3, 4, 5', () {
      expect(SkillValidators.isValidRating(1), isTrue);
      expect(SkillValidators.isValidRating(2), isTrue);
      expect(SkillValidators.isValidRating(3), isTrue);
      expect(SkillValidators.isValidRating(4), isTrue);
      expect(SkillValidators.isValidRating(5), isTrue);
    });

    test('isValidRating returns false outside 1..5', () {
      expect(SkillValidators.isValidRating(-100), isFalse);
      expect(SkillValidators.isValidRating(0), isFalse);
      expect(SkillValidators.isValidRating(6), isFalse);
    });

    test('validateSkillName trims before checking max length', () {
      expect(SkillValidators.validateSkillName('  ${'a' * 61}  '), isNotNull);
      expect(SkillValidators.validateSkillName('  ${'a' * 60}  '), isNull);
    });

    test('validateCategory trims before checking max length', () {
      expect(SkillValidators.validateCategory('  ${'b' * 33}  '), isNotNull);
      expect(SkillValidators.validateCategory('  ${'b' * 32}  '), isNull);
    });

    test('validateTargetMinutes rejects +infinity-like huge integers', () {
      expect(
        SkillValidators.validateTargetMinutes('99999999999999999999999', label: 'Daily'),
        isNotNull,
      );
    });
  });
}
