import 'package:flutter/material.dart';

import '../models/recipe.dart';
import 'recipe_recommendation.dart';

enum RecipeSortMode {
  smart,
  alphabetical,
  alphabeticalDesc,
  timeAsc,
  timeDesc,
  difficultyAsc,
  difficultyDesc,
  portionsAsc,
  portionsDesc,
  ingredientsAsc,
  ingredientsDesc,
  pantryMatch,
  recent,
}

extension RecipeSortModeExt on RecipeSortMode {
  String get label => switch (this) {
        RecipeSortMode.smart => 'Recomendadas',
        RecipeSortMode.alphabetical => 'A–Z',
        RecipeSortMode.alphabeticalDesc => 'Z–A',
        RecipeSortMode.timeAsc => 'Tempo ↑',
        RecipeSortMode.timeDesc => 'Tempo ↓',
        RecipeSortMode.difficultyAsc => 'Dificuldade ↑',
        RecipeSortMode.difficultyDesc => 'Dificuldade ↓',
        RecipeSortMode.portionsAsc => 'Porções ↑',
        RecipeSortMode.portionsDesc => 'Porções ↓',
        RecipeSortMode.ingredientsAsc => 'Ingredientes ↑',
        RecipeSortMode.ingredientsDesc => 'Ingredientes ↓',
        RecipeSortMode.pantryMatch => 'Despensa ↑',
        RecipeSortMode.recent => 'Recentes',
      };

  IconData get icon => switch (this) {
        RecipeSortMode.smart => Icons.auto_awesome,
        RecipeSortMode.alphabetical || RecipeSortMode.alphabeticalDesc =>
          Icons.sort_by_alpha,
        RecipeSortMode.timeAsc || RecipeSortMode.timeDesc => Icons.timer_outlined,
        RecipeSortMode.difficultyAsc ||
        RecipeSortMode.difficultyDesc =>
          Icons.fitness_center,
        RecipeSortMode.portionsAsc || RecipeSortMode.portionsDesc =>
          Icons.restaurant,
        RecipeSortMode.ingredientsAsc || RecipeSortMode.ingredientsDesc =>
          Icons.list_alt,
        RecipeSortMode.pantryMatch => Icons.inventory_2_outlined,
        RecipeSortMode.recent => Icons.schedule,
      };

  static RecipeSortSelection selectionFrom(RecipeSortMode mode) {
    return switch (mode) {
      RecipeSortMode.smart =>
        const RecipeSortSelection(category: RecipeSortCategory.smart),
      RecipeSortMode.alphabetical => const RecipeSortSelection(
          category: RecipeSortCategory.name,
          ascending: true,
        ),
      RecipeSortMode.alphabeticalDesc => const RecipeSortSelection(
          category: RecipeSortCategory.name,
          ascending: false,
        ),
      RecipeSortMode.timeAsc => const RecipeSortSelection(
          category: RecipeSortCategory.time,
          ascending: true,
        ),
      RecipeSortMode.timeDesc => const RecipeSortSelection(
          category: RecipeSortCategory.time,
          ascending: false,
        ),
      RecipeSortMode.difficultyAsc => const RecipeSortSelection(
          category: RecipeSortCategory.difficulty,
          ascending: true,
        ),
      RecipeSortMode.difficultyDesc => const RecipeSortSelection(
          category: RecipeSortCategory.difficulty,
          ascending: false,
        ),
      RecipeSortMode.portionsAsc => const RecipeSortSelection(
          category: RecipeSortCategory.portions,
          ascending: true,
        ),
      RecipeSortMode.portionsDesc => const RecipeSortSelection(
          category: RecipeSortCategory.portions,
          ascending: false,
        ),
      RecipeSortMode.ingredientsAsc => const RecipeSortSelection(
          category: RecipeSortCategory.ingredients,
          ascending: true,
        ),
      RecipeSortMode.ingredientsDesc => const RecipeSortSelection(
          category: RecipeSortCategory.ingredients,
          ascending: false,
        ),
      RecipeSortMode.pantryMatch => const RecipeSortSelection(
          category: RecipeSortCategory.pantryMatch,
        ),
      RecipeSortMode.recent =>
        const RecipeSortSelection(category: RecipeSortCategory.recent),
    };
  }
}

/// User-facing sort options shown in the catalog dialog (one row per category).
enum RecipeSortCategory {
  smart,
  name,
  time,
  difficulty,
  portions,
  ingredients,
  pantryMatch,
  recent,
}

extension RecipeSortCategoryExt on RecipeSortCategory {
  static const List<RecipeSortCategory> menuValues = [
    RecipeSortCategory.smart,
    RecipeSortCategory.name,
    RecipeSortCategory.time,
    RecipeSortCategory.difficulty,
    RecipeSortCategory.portions,
    RecipeSortCategory.ingredients,
    RecipeSortCategory.pantryMatch,
    RecipeSortCategory.recent,
  ];

  String get label => switch (this) {
        RecipeSortCategory.smart => 'Recomendadas',
        RecipeSortCategory.name => 'Nome',
        RecipeSortCategory.time => 'Tempo',
        RecipeSortCategory.difficulty => 'Dificuldade',
        RecipeSortCategory.portions => 'Porções',
        RecipeSortCategory.ingredients => 'Ingredientes',
        RecipeSortCategory.pantryMatch => 'Despensa',
        RecipeSortCategory.recent => 'Recentes',
      };

  IconData get icon => switch (this) {
        RecipeSortCategory.smart => Icons.auto_awesome,
        RecipeSortCategory.name => Icons.sort_by_alpha,
        RecipeSortCategory.time => Icons.timer_outlined,
        RecipeSortCategory.difficulty => Icons.fitness_center,
        RecipeSortCategory.portions => Icons.restaurant,
        RecipeSortCategory.ingredients => Icons.list_alt,
        RecipeSortCategory.pantryMatch => Icons.inventory_2_outlined,
        RecipeSortCategory.recent => Icons.schedule,
      };

  bool get canToggleDirection => switch (this) {
        RecipeSortCategory.smart ||
        RecipeSortCategory.pantryMatch ||
        RecipeSortCategory.recent =>
          false,
        _ => true,
      };

  bool get defaultAscending => true;

  String directionHint(bool ascending) => switch (this) {
        RecipeSortCategory.smart => 'Por despensa e validade',
        RecipeSortCategory.name => ascending ? 'A–Z' : 'Z–A',
        RecipeSortCategory.time =>
          ascending ? 'Mais rápidas primeiro' : 'Mais demoradas primeiro',
        RecipeSortCategory.difficulty => ascending
            ? 'Mais fáceis primeiro'
            : 'Mais difíceis primeiro',
        RecipeSortCategory.portions =>
          ascending ? 'Menos porções primeiro' : 'Mais porções primeiro',
        RecipeSortCategory.ingredients => ascending
            ? 'Menos ingredientes primeiro'
            : 'Mais ingredientes primeiro',
        RecipeSortCategory.pantryMatch => 'Melhor correspondência',
        RecipeSortCategory.recent => 'Mais recentes primeiro',
      };

  RecipeSortMode toSortMode(bool ascending) => switch (this) {
        RecipeSortCategory.smart => RecipeSortMode.smart,
        RecipeSortCategory.name => ascending
            ? RecipeSortMode.alphabetical
            : RecipeSortMode.alphabeticalDesc,
        RecipeSortCategory.time =>
          ascending ? RecipeSortMode.timeAsc : RecipeSortMode.timeDesc,
        RecipeSortCategory.difficulty => ascending
            ? RecipeSortMode.difficultyAsc
            : RecipeSortMode.difficultyDesc,
        RecipeSortCategory.portions => ascending
            ? RecipeSortMode.portionsAsc
            : RecipeSortMode.portionsDesc,
        RecipeSortCategory.ingredients => ascending
            ? RecipeSortMode.ingredientsAsc
            : RecipeSortMode.ingredientsDesc,
        RecipeSortCategory.pantryMatch => RecipeSortMode.pantryMatch,
        RecipeSortCategory.recent => RecipeSortMode.recent,
      };
}

/// Active sort: one category; tap the same category again to flip direction.
class RecipeSortSelection {
  const RecipeSortSelection({
    this.category = RecipeSortCategory.smart,
    this.ascending = true,
  });

  final RecipeSortCategory category;
  final bool ascending;

  RecipeSortMode get mode => category.toSortMode(ascending);

  bool get isDefault => category == RecipeSortCategory.smart;

  RecipeSortSelection selectCategory(RecipeSortCategory next) {
    if (next == category && next.canToggleDirection) {
      return RecipeSortSelection(category: next, ascending: !ascending);
    }
    return RecipeSortSelection(
      category: next,
      ascending: next.defaultAscending,
    );
  }
}

enum RecipeGroupMode {
  none,
  difficulty,
  portions,
  time,
  source,
  pantryReadiness,
  ratings,
}

extension RecipeGroupModeExt on RecipeGroupMode {
  String get label => switch (this) {
        RecipeGroupMode.none => 'Sem agrupamento',
        RecipeGroupMode.difficulty => 'Dificuldade',
        RecipeGroupMode.portions => 'Porções',
        RecipeGroupMode.time => 'Tempo',
        RecipeGroupMode.source => 'Origem',
        RecipeGroupMode.pantryReadiness => 'Despensa',
        RecipeGroupMode.ratings => 'Avaliações',
      };

  IconData get icon => switch (this) {
        RecipeGroupMode.none => Icons.grid_view,
        RecipeGroupMode.difficulty => Icons.fitness_center,
        RecipeGroupMode.portions => Icons.restaurant,
        RecipeGroupMode.time => Icons.timer_outlined,
        RecipeGroupMode.source => Icons.category_outlined,
        RecipeGroupMode.pantryReadiness => Icons.inventory_2_outlined,
        RecipeGroupMode.ratings => Icons.star_rate_rounded,
      };
}

class RecipeCatalogSection {
  const RecipeCatalogSection({
    required this.title,
    required this.items,
  });

  final String title;
  final List<RankedRecipe> items;
}

/// Parses minutes from strings like `"10 min"` or `"12 minutos"`.
/// Returns null when no minute value can be extracted.
int? parseEstimatedMinutes(String raw) {
  final trimmed = raw.trim().toLowerCase();
  if (trimmed.isEmpty) return null;

  final match = RegExp(r'(\d+)\s*(?:min(?:uto)?s?)').firstMatch(trimmed);
  if (match != null) {
    return int.tryParse(match.group(1)!);
  }
  return null;
}

/// Normalizes difficulty to `facil`, `medio`, or `dificil`.
String normalizeDifficulty(String raw) {
  final v = raw.trim().toLowerCase();
  return switch (v) {
    'facil' || 'fácil' => 'facil',
    'dificil' || 'difícil' => 'dificil',
    'medio' || 'médio' => 'medio',
    _ => v.isEmpty ? 'medio' : v,
  };
}

/// Lower rank = easier. Unknown difficulties sort last.
int difficultyRank(String raw) {
  return switch (normalizeDifficulty(raw)) {
    'facil' => 0,
    'medio' => 1,
    'dificil' => 2,
    _ => 3,
  };
}

/// Firestore ratings document id: `{idSource}_{recipeId}` with [idSource]
/// `global` or `custom`, matching [UserRatingsService] paths.
String recipeRatingDocumentId(Recipe recipe) =>
    '${recipe.isCustom ? 'custom' : 'global'}_${recipe.id}';

int? _userStarRating(Recipe recipe, Map<String, int>? ratingsByDocId) {
  if (ratingsByDocId == null || ratingsByDocId.isEmpty) return null;
  final v = ratingsByDocId[recipeRatingDocumentId(recipe)];
  if (v == null || v < 1 || v > 5) return null;
  return v;
}

String _ratingGroupTitle(int stars) =>
    stars == 1 ? '1 estrela' : '$stars estrelas';

String difficultySectionLabel(String raw) {
  return switch (normalizeDifficulty(raw)) {
    'facil' => 'Fácil',
    'medio' => 'Médio',
    'dificil' => 'Difícil',
    _ => 'Outros',
  };
}

int _compareTitle(RankedRecipe a, RankedRecipe b) {
  return a.recipe.title
      .toLowerCase()
      .compareTo(b.recipe.title.toLowerCase());
}

int _compareNullableInt(int? a, int? b, {required bool ascending}) {
  if (a == null && b == null) return 0;
  if (a == null) return 1;
  if (b == null) return -1;
  final cmp = a.compareTo(b);
  return ascending ? cmp : -cmp;
}

double _pantryMatchRatio(RecipeMatchScore score) {
  if (score.totalIngredients <= 0) return 0;
  return score.matchedCount / score.totalIngredients;
}

DateTime? _recipeTimestamp(RankedRecipe entry) {
  return entry.recipe.updatedAt ?? entry.recipe.createdAt;
}

/// Sorts [items]. [RecipeSortMode.smart] preserves the input order from
/// [rankRecipes].
List<RankedRecipe> sortRankedRecipes(
  List<RankedRecipe> items,
  RecipeSortMode mode,
) {
  if (mode == RecipeSortMode.smart || items.length <= 1) {
    return List<RankedRecipe>.from(items);
  }

  final sorted = List<RankedRecipe>.from(items);
  sorted.sort((a, b) {
    final cmp = switch (mode) {
      RecipeSortMode.smart => 0,
      RecipeSortMode.alphabetical => _compareTitle(a, b),
      RecipeSortMode.alphabeticalDesc => _compareTitle(b, a),
      RecipeSortMode.timeAsc => _compareNullableInt(
          parseEstimatedMinutes(a.recipe.estimatedTime),
          parseEstimatedMinutes(b.recipe.estimatedTime),
          ascending: true,
        ),
      RecipeSortMode.timeDesc => _compareNullableInt(
          parseEstimatedMinutes(a.recipe.estimatedTime),
          parseEstimatedMinutes(b.recipe.estimatedTime),
          ascending: false,
        ),
      RecipeSortMode.difficultyAsc =>
        difficultyRank(a.recipe.difficulty).compareTo(
          difficultyRank(b.recipe.difficulty),
        ),
      RecipeSortMode.difficultyDesc =>
        difficultyRank(b.recipe.difficulty).compareTo(
          difficultyRank(a.recipe.difficulty),
        ),
      RecipeSortMode.portionsAsc => _comparePortions(a, b, ascending: true),
      RecipeSortMode.portionsDesc => _comparePortions(a, b, ascending: false),
      RecipeSortMode.ingredientsAsc => a.recipe.ingredientTypeIds.length
          .compareTo(b.recipe.ingredientTypeIds.length),
      RecipeSortMode.ingredientsDesc => b.recipe.ingredientTypeIds.length
          .compareTo(a.recipe.ingredientTypeIds.length),
      RecipeSortMode.pantryMatch => _comparePantryMatch(a, b),
      RecipeSortMode.recent => _compareRecent(a, b),
    };
    if (cmp != 0) return cmp;
    return _compareTitle(a, b);
  });
  return sorted;
}

int _comparePortions(RankedRecipe a, RankedRecipe b, {required bool ascending}) {
  final pa = a.recipe.portions;
  final pb = b.recipe.portions;
  final aVal = pa < 1 ? null : pa;
  final bVal = pb < 1 ? null : pb;
  return _compareNullableInt(aVal, bVal, ascending: ascending);
}

int _comparePantryMatch(RankedRecipe a, RankedRecipe b) {
  final ratioCmp = _pantryMatchRatio(b.matchScore)
      .compareTo(_pantryMatchRatio(a.matchScore));
  if (ratioCmp != 0) return ratioCmp;

  final missingCmp = a.matchScore.missingCount.compareTo(b.matchScore.missingCount);
  if (missingCmp != 0) return missingCmp;

  return 0;
}

int _compareRecent(RankedRecipe a, RankedRecipe b) {
  final ta = _recipeTimestamp(a);
  final tb = _recipeTimestamp(b);
  if (ta == null && tb == null) return 0;
  if (ta == null) return 1;
  if (tb == null) return -1;
  return tb.compareTo(ta);
}

class _GroupBucket {
  const _GroupBucket({required this.title, required this.matches});

  final String title;
  final bool Function(RankedRecipe) matches;
}

List<RecipeCatalogSection> groupRankedRecipes(
  List<RankedRecipe> items,
  RecipeGroupMode mode, {
  Map<String, int>? ratingsByDocId,
}) {
  if (mode == RecipeGroupMode.none) {
    return [
      RecipeCatalogSection(title: '', items: List<RankedRecipe>.from(items)),
    ];
  }

  final buckets = switch (mode) {
    RecipeGroupMode.difficulty => [
      _GroupBucket(
        title: 'Fácil',
        matches: (e) => normalizeDifficulty(e.recipe.difficulty) == 'facil',
      ),
      _GroupBucket(
        title: 'Médio',
        matches: (e) => normalizeDifficulty(e.recipe.difficulty) == 'medio',
      ),
      _GroupBucket(
        title: 'Difícil',
        matches: (e) => normalizeDifficulty(e.recipe.difficulty) == 'dificil',
      ),
      _GroupBucket(
        title: 'Outros',
        matches: (e) {
          final d = normalizeDifficulty(e.recipe.difficulty);
          return d != 'facil' && d != 'medio' && d != 'dificil';
        },
      ),
    ],
    RecipeGroupMode.portions => [
      _GroupBucket(
        title: '1 porção',
        matches: (e) => e.recipe.portions == 1,
      ),
      _GroupBucket(
        title: '2–4 porções',
        matches: (e) => e.recipe.portions >= 2 && e.recipe.portions <= 4,
      ),
      _GroupBucket(
        title: '5+ porções',
        matches: (e) => e.recipe.portions >= 5,
      ),
      _GroupBucket(
        title: 'Sem porções',
        matches: (e) => e.recipe.portions < 1,
      ),
    ],
    RecipeGroupMode.time => [
      _GroupBucket(
        title: 'Rápidas (<15 min)',
        matches: (e) {
          final m = parseEstimatedMinutes(e.recipe.estimatedTime);
          return m != null && m < 15;
        },
      ),
      _GroupBucket(
        title: 'Médias (15–30 min)',
        matches: (e) {
          final m = parseEstimatedMinutes(e.recipe.estimatedTime);
          return m != null && m >= 15 && m <= 30;
        },
      ),
      _GroupBucket(
        title: 'Longas (>30 min)',
        matches: (e) {
          final m = parseEstimatedMinutes(e.recipe.estimatedTime);
          return m != null && m > 30;
        },
      ),
      _GroupBucket(
        title: 'Sem tempo',
        matches: (e) => parseEstimatedMinutes(e.recipe.estimatedTime) == null,
      ),
    ],
    RecipeGroupMode.source => [
      _GroupBucket(
        title: 'Catálogo',
        matches: (e) => !e.recipe.isCustom,
      ),
      _GroupBucket(
        title: 'Personalizadas',
        matches: (e) => e.recipe.isCustom,
      ),
    ],
    RecipeGroupMode.pantryReadiness => [
      _GroupBucket(
        title: 'Prontas',
        matches: (e) =>
            e.matchScore.totalIngredients > 0 && e.matchScore.missingCount == 0,
      ),
      _GroupBucket(
        title: 'Quase',
        matches: (e) =>
            e.matchScore.totalIngredients > 0 &&
            e.matchScore.missingCount >= 1 &&
            e.matchScore.missingCount <= 2,
      ),
      _GroupBucket(
        title: 'Faltam vários',
        matches: (e) =>
            e.matchScore.totalIngredients > 0 && e.matchScore.missingCount >= 3,
      ),
      _GroupBucket(
        title: 'Sem ingredientes listados',
        matches: (e) => e.matchScore.totalIngredients == 0,
      ),
    ],
    RecipeGroupMode.ratings => [
      for (var stars = 5; stars >= 1; stars--)
        _GroupBucket(
          title: _ratingGroupTitle(stars),
          matches: (e) => _userStarRating(e.recipe, ratingsByDocId) == stars,
        ),
      _GroupBucket(
        title: 'Sem avaliação',
        matches: (e) => _userStarRating(e.recipe, ratingsByDocId) == null,
      ),
    ],
    RecipeGroupMode.none => throw StateError('handled above'),
  };

  final sections = <RecipeCatalogSection>[];
  for (final bucket in buckets) {
    final groupItems =
        items.where(bucket.matches).toList(growable: false);
    if (groupItems.isEmpty) continue;
    sections.add(RecipeCatalogSection(title: bucket.title, items: groupItems));
  }
  return sections;
}

/// Applies sort then group. When grouping is none, returns a single section
/// with an empty title.
List<RecipeCatalogSection> prepareRecipeCatalog(
  List<RankedRecipe> ranked,
  RecipeSortMode sortMode,
  RecipeGroupMode groupMode, {
  Map<String, int>? ratingsByDocId,
}) {
  return prepareRecipeCatalogFromSelection(
    ranked,
    RecipeSortModeExt.selectionFrom(sortMode),
    groupMode,
    ratingsByDocId: ratingsByDocId,
  );
}

List<RecipeCatalogSection> prepareRecipeCatalogFromSelection(
  List<RankedRecipe> ranked,
  RecipeSortSelection sort,
  RecipeGroupMode groupMode, {
  Map<String, int>? ratingsByDocId,
}) {
  final sortMode = sort.mode;
  final sorted = sortRankedRecipes(ranked, sortMode);
  if (groupMode == RecipeGroupMode.none) {
    return [RecipeCatalogSection(title: '', items: sorted)];
  }
  return groupRankedRecipes(sorted, groupMode, ratingsByDocId: ratingsByDocId)
      .map(
        (section) => RecipeCatalogSection(
          title: section.title,
          items: sortRankedRecipes(section.items, sortMode),
        ),
      )
      .toList(growable: false);
}
