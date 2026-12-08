/// Source of a logged practice session.
enum SessionSource {
  manual('manual'),
  timer('timer');

  const SessionSource(this.storageValue);

  final String storageValue;

  static SessionSource fromStorage(String? value) {
    for (final item in SessionSource.values) {
      if (item.storageValue == value) {
        return item;
      }
    }
    return SessionSource.manual;
  }
}

/// Represents a completed practice session belonging to a [Skill].
class PracticeSession {
  const PracticeSession({
    this.id,
    required this.skillId,
    required this.practicedAtMs,
    required this.durationMinutes,
    this.notes = '',
    required this.rating,
    this.source = SessionSource.manual,
    required this.createdAtMs,
  }) : assert(durationMinutes > 0, 'durationMinutes must be > 0'),
       assert(rating >= 1 && rating <= 5, 'rating must be between 1 and 5');

  final int? id;
  final int skillId;

  /// Practice timestamp stored as UTC epoch milliseconds.
  final int practicedAtMs;

  /// Positive duration in whole minutes.
  final int durationMinutes;

  final String notes;

  /// Self-rating from 1 to 5.
  final int rating;

  final SessionSource source;
  final int createdAtMs;

  PracticeSession copyWith({
    int? id,
    int? skillId,
    int? practicedAtMs,
    int? durationMinutes,
    String? notes,
    int? rating,
    SessionSource? source,
    int? createdAtMs,
  }) {
    return PracticeSession(
      id: id ?? this.id,
      skillId: skillId ?? this.skillId,
      practicedAtMs: practicedAtMs ?? this.practicedAtMs,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      notes: notes ?? this.notes,
      rating: rating ?? this.rating,
      source: source ?? this.source,
      createdAtMs: createdAtMs ?? this.createdAtMs,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'skill_id': skillId,
      'practiced_at_ms': practicedAtMs,
      'duration_minutes': durationMinutes,
      'notes': notes,
      'rating': rating,
      'source': source.storageValue,
      'created_at_ms': createdAtMs,
    };
  }

  factory PracticeSession.fromMap(Map<String, Object?> map) {
    return PracticeSession(
      id: map['id'] as int?,
      skillId: map['skill_id'] as int,
      practicedAtMs: map['practiced_at_ms'] as int,
      durationMinutes: map['duration_minutes'] as int,
      notes: (map['notes'] as String?) ?? '',
      rating: map['rating'] as int,
      source: SessionSource.fromStorage(map['source'] as String?),
      createdAtMs: map['created_at_ms'] as int,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is PracticeSession &&
            other.id == id &&
            other.skillId == skillId &&
            other.practicedAtMs == practicedAtMs &&
            other.durationMinutes == durationMinutes &&
            other.notes == notes &&
            other.rating == rating &&
            other.source == source &&
            other.createdAtMs == createdAtMs);
  }

  @override
  int get hashCode => Object.hash(
    id,
    skillId,
    practicedAtMs,
    durationMinutes,
    notes,
    rating,
    source,
    createdAtMs,
  );
}
