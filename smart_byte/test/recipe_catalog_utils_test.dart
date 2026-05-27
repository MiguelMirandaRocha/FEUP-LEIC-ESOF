import 'package:flutter_test/flutter_test.dart';
import 'package:smart_byte/models/recipe.dart';
import 'package:smart_byte/utils/recipe_catalog_utils.dart';
import 'package:smart_byte/utils/recipe_recommendation.dart';

RankedRecipe _ranked({
  required String id,
  String title = '',
  String difficulty = 'medio',
  String estimatedTime = '30 min',
  int portions = 2,
  List<String> typeIds = const [],
  String? source,
  DateTime? createdAt,
  DateTime? updatedAt,
  RecipeMatchScore? matchScore,
}) {
  final recipe = Recipe(
    id: id,
    title: title.isEmpty ? id : title,
    description: '',
    difficulty: difficulty,
    estimatedTime: estimatedTime,
    portions: portions,
    ingredients: typeIds
        .map((t) => RecipeIngredient(ingredientTypeId: t))
        .toList(growable: false),
    steps: const [],
    source: source,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
  return RankedRecipe(
    recipe: recipe,
    matchScore: matchScore ??
        RecipeMatchScore(
          totalIngredients: typeIds.length,
          matchedCount: 0,
          missingCount: typeIds.length,
          expiringMatchCount: 0,
          score: 0,
        ),
  );
}

void main() {
  group('parseEstimatedMinutes', () {
    test('parses "10 min"', () {
      expect(parseEstimatedMinutes('10 min'), 10);
    });

    test('parses "12 minutos"', () {
      expect(parseEstimatedMinutes('12 minutos'), 12);
    });

    test('returns null for empty string', () {
      expect(parseEstimatedMinutes(''), isNull);
    });

    test('returns null for non-minute formats', () {
      expect(parseEstimatedMinutes('1h 30'), isNull);
    });
  });

  group('normalizeDifficulty / difficultyRank', () {
    test('normalizes accented values', () {
      expect(normalizeDifficulty('fácil'), 'facil');
      expect(normalizeDifficulty('Difícil'), 'dificil');
    });

    test('ranks easy before hard', () {
      expect(
        difficultyRank('facil').compareTo(difficultyRank('dificil')),
        lessThan(0),
      );
    });
  });

  group('sortRankedRecipes', () {
    test('smart preserves input order', () {
      final items = [
        _ranked(id: 'b', title: 'Beta'),
        _ranked(id: 'a', title: 'Alpha'),
      ];
      final sorted = sortRankedRecipes(items, RecipeSortMode.smart);
      expect(sorted.map((e) => e.recipe.id).toList(), ['b', 'a']);
    });

    test('alphabetical sorts by title', () {
      final items = [
        _ranked(id: 'z', title: 'Zebra'),
        _ranked(id: 'a', title: 'Alpha'),
      ];
      final sorted = sortRankedRecipes(items, RecipeSortMode.alphabetical);
      expect(sorted.map((e) => e.recipe.title).toList(), ['Alpha', 'Zebra']);
    });

    test('timeAsc sorts by parsed minutes', () {
      final items = [
        _ranked(id: 'slow', estimatedTime: '60 min'),
        _ranked(id: 'fast', estimatedTime: '5 min'),
        _ranked(id: 'mid', estimatedTime: '30 min'),
      ];
      final sorted = sortRankedRecipes(items, RecipeSortMode.timeAsc);
      expect(
        sorted.map((e) => e.recipe.id).toList(),
        ['fast', 'mid', 'slow'],
      );
    });

    test('difficultyAsc sorts facil before dificil', () {
      final items = [
        _ranked(id: 'hard', difficulty: 'dificil'),
        _ranked(id: 'easy', difficulty: 'facil'),
        _ranked(id: 'mid', difficulty: 'medio'),
      ];
      final sorted = sortRankedRecipes(items, RecipeSortMode.difficultyAsc);
      expect(sorted.map((e) => e.recipe.id).toList(), ['easy', 'mid', 'hard']);
    });

    test('pantryMatch sorts by match ratio then missing', () {
      final items = [
        _ranked(
          id: 'low',
          typeIds: ['a', 'b', 'c'],
          matchScore: const RecipeMatchScore(
            totalIngredients: 3,
            matchedCount: 1,
            missingCount: 2,
            expiringMatchCount: 0,
            score: 10,
          ),
        ),
        _ranked(
          id: 'high',
          typeIds: ['a', 'b'],
          matchScore: const RecipeMatchScore(
            totalIngredients: 2,
            matchedCount: 2,
            missingCount: 0,
            expiringMatchCount: 0,
            score: 20,
          ),
        ),
      ];
      final sorted = sortRankedRecipes(items, RecipeSortMode.pantryMatch);
      expect(sorted.map((e) => e.recipe.id).toList(), ['high', 'low']);
    });

    test('recent sorts by updatedAt desc', () {
      final items = [
        _ranked(
          id: 'old',
          updatedAt: DateTime(2024, 1, 1),
        ),
        _ranked(
          id: 'new',
          updatedAt: DateTime(2026, 1, 1),
        ),
      ];
      final sorted = sortRankedRecipes(items, RecipeSortMode.recent);
      expect(sorted.map((e) => e.recipe.id).toList(), ['new', 'old']);
    });
  });

  group('groupRankedRecipes', () {
    test('none returns single section with all items', () {
      final items = [_ranked(id: 'a'), _ranked(id: 'b')];
      final sections = groupRankedRecipes(items, RecipeGroupMode.none);
      expect(sections, hasLength(1));
      expect(sections.first.items, hasLength(2));
    });

    test('difficulty buckets recipes', () {
      final items = [
        _ranked(id: 'e', difficulty: 'facil'),
        _ranked(id: 'h', difficulty: 'dificil'),
      ];
      final sections = groupRankedRecipes(items, RecipeGroupMode.difficulty);
      expect(sections.map((s) => s.title).toList(), ['Fácil', 'Difícil']);
      expect(sections[0].items.single.recipe.id, 'e');
      expect(sections[1].items.single.recipe.id, 'h');
    });

    test('portions buckets recipes', () {
      final items = [
        _ranked(id: 'one', portions: 1),
        _ranked(id: 'many', portions: 6),
      ];
      final sections = groupRankedRecipes(items, RecipeGroupMode.portions);
      expect(sections.map((s) => s.title), ['1 porção', '5+ porções']);
    });

    test('pantryReadiness groups by missing count', () {
      final items = [
        _ranked(
          id: 'ready',
          typeIds: ['a', 'b'],
          matchScore: const RecipeMatchScore(
            totalIngredients: 2,
            matchedCount: 2,
            missingCount: 0,
            expiringMatchCount: 0,
            score: 20,
          ),
        ),
        _ranked(
          id: 'almost',
          typeIds: ['a', 'b', 'c'],
          matchScore: const RecipeMatchScore(
            totalIngredients: 3,
            matchedCount: 2,
            missingCount: 1,
            expiringMatchCount: 0,
            score: 20,
          ),
        ),
      ];
      final sections =
          groupRankedRecipes(items, RecipeGroupMode.pantryReadiness);
      expect(sections.map((s) => s.title), ['Prontas', 'Quase']);
    });

    test('omits empty sections', () {
      final items = [_ranked(id: 'only', difficulty: 'facil')];
      final sections = groupRankedRecipes(items, RecipeGroupMode.difficulty);
      expect(sections, hasLength(1));
      expect(sections.first.title, 'Fácil');
    });

    test('ratings buckets by star count and unrated', () {
      final items = [
        _ranked(id: 'a', title: 'Five', source: null),
        _ranked(id: 'b', title: 'Two', source: null),
        _ranked(id: 'c', title: 'Custom', source: 'custom'),
        _ranked(id: 'd', title: 'None', source: null),
      ];
      final ratings = {
        'global_a': 5,
        'global_b': 2,
        'custom_c': 4,
      };
      final sections = groupRankedRecipes(
        items,
        RecipeGroupMode.ratings,
        ratingsByDocId: ratings,
      );
      expect(sections.map((s) => s.title).toList(), [
        '5 estrelas',
        '4 estrelas',
        '2 estrelas',
        'Sem avaliação',
      ]);
      expect(sections[0].items.single.recipe.title, 'Five');
      expect(sections[1].items.single.recipe.title, 'Custom');
      expect(sections[2].items.single.recipe.title, 'Two');
      expect(sections[3].items.single.recipe.title, 'None');
    });
  });

  group('RecipeSortSelection', () {
    test('selectCategory toggles direction when same category', () {
      const sel = RecipeSortSelection(
        category: RecipeSortCategory.time,
        ascending: true,
      );
      final flipped = sel.selectCategory(RecipeSortCategory.time);
      expect(flipped.ascending, isFalse);
      expect(flipped.mode, RecipeSortMode.timeDesc);
    });

    test('selectCategory resets ascending for new category', () {
      const sel = RecipeSortSelection(
        category: RecipeSortCategory.time,
        ascending: false,
      );
      final name = sel.selectCategory(RecipeSortCategory.name);
      expect(name.category, RecipeSortCategory.name);
      expect(name.ascending, isTrue);
      expect(name.mode, RecipeSortMode.alphabetical);
    });

    test('smart category does not toggle', () {
      const sel = RecipeSortSelection(category: RecipeSortCategory.smart);
      final again = sel.selectCategory(RecipeSortCategory.smart);
      expect(again.ascending, isTrue);
      expect(again.mode, RecipeSortMode.smart);
    });
  });

  group('prepareRecipeCatalog', () {
    test('sorts within each group when grouped', () {
      final items = [
        _ranked(id: 'z', title: 'Zebra', difficulty: 'facil'),
        _ranked(id: 'a', title: 'Alpha', difficulty: 'facil'),
        _ranked(id: 'm', title: 'Mango', difficulty: 'medio'),
      ];
      final sections = prepareRecipeCatalog(
        items,
        RecipeSortMode.alphabetical,
        RecipeGroupMode.difficulty,
      );
      expect(sections[0].title, 'Fácil');
      expect(
        sections[0].items.map((e) => e.recipe.title).toList(),
        ['Alpha', 'Zebra'],
      );
    });
  });
}
