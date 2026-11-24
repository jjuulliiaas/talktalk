enum WordCategory {
  techCs('Tech & CS'),
  academic('Academic'),
  idioms('Idioms'),
  general('General');

  const WordCategory(this.label);

  final String label;

  /// Returns `null` for an unknown label, so AI validation can reject it.
  static WordCategory? tryParseLabel(String label) {
    final normalized = label.trim().toLowerCase();
    for (final category in values) {
      if (category.label.toLowerCase() == normalized) return category;
    }
    return null;
  }
}
