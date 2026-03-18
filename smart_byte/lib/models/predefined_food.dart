class PredefinedFood {
  const PredefinedFood({
    required this.key,
    required this.name,
    required this.tags,
  });

  /// Stable identifier used in Firestore references.
  final String key;

  /// Display name (normalized), e.g. "Leite".
  final String name;

  /// Tags to classify the food, e.g. ["dairy"].
  final List<String> tags;
}

