import 'package:cloud_firestore/cloud_firestore.dart';

/// Global recipe document: `recipes/{recipeId}`.
///
/// This model is intentionally simple: it stores only foreign keys to
/// `ingredient_types` via [ingredientTypeIds]. User-specific data (favorites,
/// ratings, etc.) is handled elsewhere in later iterations.
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.estimatedTime,
    required this.portions,
    required this.ingredientTypeIds,
    required this.steps,
    this.image,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final String difficulty; // facil | medio | dificil
  final String estimatedTime;
  final int portions;
  final List<String> ingredientTypeIds;
  /// Ordered step-by-step instructions for preparing the recipe.
  final List<String> steps;
  final String? image; // asset path OR url

  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Recipe.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};

    DateTime? ts(Object? v) {
      if (v is Timestamp) return v.toDate();
      if (v is String) return DateTime.tryParse(v);
      return null;
    }

    final ingredientIdsRaw = d['ingredientTypeIds'];
    final ingredientIds = (ingredientIdsRaw is List)
        ? ingredientIdsRaw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : const <String>[];

    final stepsRaw = d['steps'];
    final steps = (stepsRaw is List)
        ? stepsRaw.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList()
        : const <String>[];

    return Recipe(
      id: doc.id,
      title: (d['title'] as String?)?.trim().isNotEmpty == true
          ? (d['title'] as String).trim()
          : 'Untitled',
      description: (d['description'] as String?)?.trim() ?? '',
      difficulty: (d['difficulty'] as String?)?.trim() ?? 'medio',
      estimatedTime: (d['estimatedTime'] as String?)?.trim() ?? '',
      portions: (d['portions'] as num?)?.toInt() ?? 0,
      ingredientTypeIds: ingredientIds,
      steps: steps,
      image: (d['image'] as String?)?.trim().isNotEmpty == true
          ? (d['image'] as String).trim()
          : null,
      createdAt: ts(d['createdAt']),
      updatedAt: ts(d['updatedAt']),
    );
  }
}
