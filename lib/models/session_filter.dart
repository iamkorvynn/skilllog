/// Date range filter options for searching practice sessions.
enum DateRangeFilter {
  today('Today'),
  thisWeek('This Week'),
  thisMonth('This Month'),
  all('All');

  const DateRangeFilter(this.label);

  final String label;
}

/// Filter criteria for querying or filtering practice sessions.
class SessionFilter {
  const SessionFilter({
    this.query = '',
    this.skillId,
    this.dateRange = DateRangeFilter.all,
  });

  final String query;
  final int? skillId;
  final DateRangeFilter dateRange;

  bool get isActive =>
      query.trim().isNotEmpty ||
      skillId != null ||
      dateRange != DateRangeFilter.all;

  SessionFilter copyWith({
    String? query,
    int? skillId,
    bool clearSkillId = false,
    DateRangeFilter? dateRange,
  }) {
    return SessionFilter(
      query: query ?? this.query,
      skillId: clearSkillId ? null : (skillId ?? this.skillId),
      dateRange: dateRange ?? this.dateRange,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is SessionFilter &&
            other.query == query &&
            other.skillId == skillId &&
            other.dateRange == dateRange);
  }

  @override
  int get hashCode => Object.hash(query, skillId, dateRange);
}
