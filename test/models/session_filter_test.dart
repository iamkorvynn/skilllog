import 'package:flutter_test/flutter_test.dart';
import 'package:skilllog/models/session_filter.dart';

void main() {
  group('SessionFilter', () {
    test('defaults to empty query, null skillId, and all date range', () {
      const filter = SessionFilter();
      expect(filter.query, '');
      expect(filter.skillId, isNull);
      expect(filter.dateRange, DateRangeFilter.all);
      expect(filter.isActive, isFalse);
    });

    test('isActive returns true when any criterion is set', () {
      expect(const SessionFilter(query: 'chord').isActive, isTrue);
      expect(const SessionFilter(skillId: 2).isActive, isTrue);
      expect(
        const SessionFilter(dateRange: DateRangeFilter.thisWeek).isActive,
        isTrue,
      );
    });

    test('copyWith clears skillId when clearSkillId is true', () {
      const initial = SessionFilter(
        query: 'scale',
        skillId: 3,
        dateRange: DateRangeFilter.today,
      );
      final cleared = initial.copyWith(clearSkillId: true);
      expect(cleared.skillId, isNull);
      expect(cleared.query, 'scale');
      expect(cleared.dateRange, DateRangeFilter.today);
    });
  });
}
