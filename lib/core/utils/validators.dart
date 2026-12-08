/// Form and domain validation helpers for SkillLog.
class SkillValidators {
  const SkillValidators._();

  static String? validateSkillName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter a skill name';
    }
    if (trimmed.length > 60) {
      return 'Keep skill name under 60 characters';
    }
    return null;
  }

  static String? validateCategory(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Select or enter a category';
    }
    if (trimmed.length > 32) {
      return 'Keep category under 32 characters';
    }
    return null;
  }

  static String? validateTargetMinutes(String? value, {required String label}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter $label target (0 for none)';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 0) {
      return '$label target must be 0 or greater';
    }
    if (parsed > 10080) {
      return '$label target is too large';
    }
    return null;
  }

  static String? validateSessionDuration(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter practice duration in minutes';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Duration must be a whole number of minutes';
    }
    if (parsed <= 0) {
      return 'Duration must be at least 1 minute';
    }
    if (parsed > 1440) {
      return 'Single session cannot exceed 1440 minutes';
    }
    return null;
  }

  static bool isValidRating(int rating) => rating >= 1 && rating <= 5;
}
