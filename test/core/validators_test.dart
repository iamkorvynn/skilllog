import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/core/utils/validators.dart';

void main() {
  group('SkillValidators', () {
    test('validateSkillName rejects empty and overly long names', () {
      expect(SkillValidators.validateSkillName(null), isNotNull);
      expect(SkillValidators.validateSkillName('   '), isNotNull);
      expect(SkillValidators.validateSkillName('a' * 61), isNotNull);
      expect(SkillValidators.validateSkillName('Acoustic Guitar'), isNull);
    });

    test('validateCategory rejects empty and overly long categories', () {
      expect(SkillValidators.validateCategory(''), isNotNull);
      expect(SkillValidators.validateCategory('   '), isNotNull);
      expect(SkillValidators.validateCategory('x' * 33), isNotNull);
      expect(SkillValidators.validateCategory('Music'), isNull);
      expect(SkillValidators.validateCategory('Woodworking'), isNull);
    });

    test('validateTargetMinutes allows 0 and positive integers, rejects negative', () {
      expect(
        SkillValidators.validateTargetMinutes('', label: 'Daily'),
        isNotNull,
      );
      expect(
        SkillValidators.validateTargetMinutes('-5', label: 'Daily'),
        isNotNull,
      );
      expect(
        SkillValidators.validateTargetMinutes('abc', label: 'Daily'),
        isNotNull,
      );
      expect(
        SkillValidators.validateTargetMinutes('10081', label: 'Weekly'),
        isNotNull,
      );
      expect(
        SkillValidators.validateTargetMinutes('0', label: 'Daily'),
        isNull,
      );
      expect(
        SkillValidators.validateTargetMinutes('45', label: 'Daily'),
        isNull,
      );
    });

    test('validateSessionDuration rejects 0, negative, and non-integers', () {
      expect(SkillValidators.validateSessionDuration(''), isNotNull);
      expect(SkillValidators.validateSessionDuration('0'), isNotNull);
      expect(SkillValidators.validateSessionDuration('-10'), isNotNull);
      expect(SkillValidators.validateSessionDuration('12.5'), isNotNull);
      expect(SkillValidators.validateSessionDuration('1441'), isNotNull);
      expect(SkillValidators.validateSessionDuration('1'), isNull);
      expect(SkillValidators.validateSessionDuration('45'), isNull);
    });

    test('isValidRating accepts 1..5 only', () {
      expect(SkillValidators.isValidRating(0), isFalse);
      expect(SkillValidators.isValidRating(6), isFalse);
      for (var r = 1; r <= 5; r++) {
        expect(SkillValidators.isValidRating(r), isTrue);
      }
    });

    test('validateSkillName accepts exact 60-char boundary and trims whitespace', () {
      expect(SkillValidators.validateSkillName('  ${'a' * 60}  '), isNull);
      expect(SkillValidators.validateSkillName(''), isNotNull);
    });

    test('validateCategory accepts exact 32-char boundary', () {
      expect(SkillValidators.validateCategory('c' * 32), isNull);
      expect(SkillValidators.validateCategory(null), isNotNull);
    });

    test('validateTargetMinutes accepts 10080 upper bound and rejects null', () {
      expect(SkillValidators.validateTargetMinutes(null, label: 'Daily'), isNotNull);
      expect(
        SkillValidators.validateTargetMinutes('10080', label: 'Weekly'),
        isNull,
      );
    });

    test('validateSessionDuration accepts 1440 upper bound and rejects null/whitespace', () {
      expect(SkillValidators.validateSessionDuration(null), isNotNull);
      expect(SkillValidators.validateSessionDuration('   '), isNotNull);
      expect(SkillValidators.validateSessionDuration('1440'), isNull);
    });

    test('isValidRating rejects negative values', () {
      expect(SkillValidators.isValidRating(-1), isFalse);
      expect(SkillValidators.isValidRating(100), isFalse);
    });
  });
}
