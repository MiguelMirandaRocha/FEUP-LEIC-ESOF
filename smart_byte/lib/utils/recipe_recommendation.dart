import '../models/recipe.dart';
import 'pantry_index.dart';

/// Tunable scoring weights for recipe ranking.
class RecipeScoringWeights {
  const RecipeScoringWeights._();

  static const double overlap = 10;
  static const double expiringToday = 100;
  static const double expiringTomorrow = 80;
  static const double expiringIn2Days = 60;
  static const double expiringIn3Days = 40;
}

/// Pantry overlap and urgency metrics for a single recipe.
class RecipeMatchScore {
  const RecipeMatchScore({
    required this.totalIngredients,
    required this.matchedCount,
    required this.missingCount,
    required this.expiringMatchCount,
    required this.score,
  });

  final int totalIngredients;
  final int matchedCount;
  final int missingCount;

  /// Matched ingredients whose pantry stock expires within 0–3 days.
  final int expiringMatchCount;
  final double score;
}

/// Recipe paired with its recommendation score (for sorted lists).
class RankedRecipe {
  const RankedRecipe({
    required this.recipe,
    required this.matchScore,
  });

  final Recipe recipe;
  final RecipeMatchScore matchScore;
}

/// Scores [recipe] against [pantry] using overlap and expiry urgency.
RecipeMatchScore scoreRecipe(Recipe recipe, PantryIndex pantry) {
  final typeIds = recipe.ingredientTypeIds.toSet();

  var matchedCount = 0;
  var missingCount = 0;
  var expiringMatchCount = 0;
  var score = 0.0;

  for (final typeId in typeIds) {
    final entry = pantry.entryFor(typeId);
    if (entry == null) {
      missingCount++;
      continue;
    }

    matchedCount++;
    score += RecipeScoringWeights.overlap;

    final daysLeft = entry.daysLeft;
    if (daysLeft != null && daysLeft >= 0 && daysLeft <= 3) {
      expiringMatchCount++;
      score += _urgencyBonus(daysLeft);
    }
  }

  return RecipeMatchScore(
    totalIngredients: typeIds.length,
    matchedCount: matchedCount,
    missingCount: missingCount,
    expiringMatchCount: expiringMatchCount,
    score: score,
  );
}

double _urgencyBonus(int daysLeft) {
  return switch (daysLeft) {
    0 => RecipeScoringWeights.expiringToday,
    1 => RecipeScoringWeights.expiringTomorrow,
    2 => RecipeScoringWeights.expiringIn2Days,
    3 => RecipeScoringWeights.expiringIn3Days,
    _ => 0,
  };
}

/// Returns [recipes] sorted by score (desc), missing count (asc), then title.
List<RankedRecipe> rankRecipes(List<Recipe> recipes, PantryIndex pantry) {
  final ranked = recipes
      .map(
        (r) => RankedRecipe(
          recipe: r,
          matchScore: scoreRecipe(r, pantry),
        ),
      )
      .toList(growable: false);

  final sorted = List<RankedRecipe>.from(ranked)
    ..sort((a, b) {
      final byScore = b.matchScore.score.compareTo(a.matchScore.score);
      if (byScore != 0) return byScore;

      final byMissing =
          a.matchScore.missingCount.compareTo(b.matchScore.missingCount);
      if (byMissing != 0) return byMissing;

      return a.recipe.title
          .toLowerCase()
          .compareTo(b.recipe.title.toLowerCase());
    });

  return sorted;
}
