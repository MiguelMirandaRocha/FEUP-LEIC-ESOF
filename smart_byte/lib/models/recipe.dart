import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_byte/models/macros.dart';

class RecipeIngredient {
  const RecipeIngredient({
    required this.ingredientTypeId,
    this.amount,
    this.unit,
    this.note,
  });

  final String ingredientTypeId;
  final double? amount;
  final String? unit;
  final String? note;

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    final rawAmount = json['amount'];
    final amount =
        rawAmount is num ? rawAmount.toDouble() : double.tryParse('$rawAmount');
    final unit = (json['unit'] as String?)?.trim();
    final note = (json['note'] as String?)?.trim();

    return RecipeIngredient(
      ingredientTypeId: (json['ingredientTypeId'] as String?)?.trim() ?? '',
      amount: amount,
      unit: (unit != null && unit.isNotEmpty) ? unit : null,
      note: (note != null && note.isNotEmpty) ? note : null,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'ingredientTypeId': ingredientTypeId,
        'amount': amount,
        'unit': unit,
        'note': note,
      };
}


/// Global recipe document: `recipes/{recipeId}`.
///
/// This model is intentionally simple: it stores only foreign keys to
/// `ingredient_types` via [ingredients]. User-specific data (favorites,
/// ratings, etc.) is handled elsewhere in later iterations.
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.estimatedTime,
    required this.portions,
    required this.ingredients,
    required this.steps,
    this.image,
    this.source,
    this.ownerId,
    this.createdAt,
    this.updatedAt,
    this.macros,
  });

  final String id;
  final String title;
  final String description;
  final String difficulty; // facil | medio | dificil
  final String estimatedTime;
  final int portions;
  final List<RecipeIngredient> ingredients;
  /// Ordered step-by-step instructions for preparing the recipe.
  final List<String> steps;
  final String? image; // asset path OR url

  /// 'global' | 'custom' (optional, defaults to null for legacy docs).
  final String? source;

  /// Present only for user-owned recipes (optional).
  final String? ownerId;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  final RecipeMacros? macros;

  bool get isCustom => (source ?? '').toLowerCase() == 'custom';

  /// Convenience FK list (in the same order as [ingredients]).
  List<String> get ingredientTypeIds =>
      ingredients.map((e) => e.ingredientTypeId).where((e) => e.isNotEmpty).toList();

  factory Recipe.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};

    DateTime? ts(Object? v) {
      if (v is Timestamp) return v.toDate();
      if (v is String) return DateTime.tryParse(v);
      return null;
    }

    // Preferred: structured ingredients.
    final ingredientsRaw = d['ingredients'];
    final ingredients = (ingredientsRaw is List)
        ? ingredientsRaw
            .whereType<Map>()
            .map((m) => RecipeIngredient.fromJson(m.cast<String, dynamic>()))
            .where((e) => e.ingredientTypeId.trim().isNotEmpty)
            .toList(growable: false)
        : const <RecipeIngredient>[];

    // Backward-compat: old field was ingredientTypeIds only.
    final legacyIngredientIdsRaw = d['ingredientTypeIds'];
    final legacyIngredientIds = (legacyIngredientIdsRaw is List)
        ? legacyIngredientIdsRaw
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList(growable: false)
        : const <String>[];

    final resolvedIngredients = ingredients.isNotEmpty
        ? ingredients
        : legacyIngredientIds
            .map((id) => RecipeIngredient(ingredientTypeId: id))
            .toList(growable: false);

    final stepsRaw = d['steps'];
    final steps = (stepsRaw is List)
        ? stepsRaw.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList()
        : const <String>[];

    final macrosRaw = d['macros'];
    final macros = (macrosRaw is Map)
        ? RecipeMacros.fromJson(macrosRaw.cast<String, dynamic>())
        : null;

    return Recipe(
      id: doc.id,
      title: (d['title'] as String?)?.trim().isNotEmpty == true
          ? (d['title'] as String).trim()
          : 'Untitled',
      description: (d['description'] as String?)?.trim() ?? '',
      difficulty: (d['difficulty'] as String?)?.trim() ?? 'medio',
      estimatedTime: (d['estimatedTime'] as String?)?.trim() ?? '',
      portions: (d['portions'] as num?)?.toInt() ?? 0,
      ingredients: resolvedIngredients,
      steps: steps,
      macros: macros,
      image: (d['image'] as String?)?.trim().isNotEmpty == true
          ? (d['image'] as String).trim()
          : null,
      source: (d['source'] as String?)?.trim().isNotEmpty == true
          ? (d['source'] as String).trim()
          : null,
      ownerId: (d['ownerId'] as String?)?.trim().isNotEmpty == true
          ? (d['ownerId'] as String).trim()
          : null,
      createdAt: ts(d['createdAt']),
      updatedAt: ts(d['updatedAt']),
    );
  }
}
