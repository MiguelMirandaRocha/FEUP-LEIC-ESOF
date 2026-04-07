class Recipe {
  final String label;
  final String image;
  final String source;
  final String url;
  final List<String> ingredientLines;
  final double calories;
  final double totalTime;

  Recipe({
    required this.label,
    required this.image,
    required this.source,
    required this.url,
    required this.ingredientLines,
    required this.calories,
    required this.totalTime,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      label: json['label'] ?? 'Unknown Recipe',
      image: json['image'] ?? '',
      source: json['source'] ?? 'Unknown Source',
      url: json['url'] ?? '',
      ingredientLines: List<String>.from(json['ingredientLines'] ?? []),
      calories: (json['calories'] as num?)?.toDouble() ?? 0.0,
      totalTime: (json['totalTime'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
