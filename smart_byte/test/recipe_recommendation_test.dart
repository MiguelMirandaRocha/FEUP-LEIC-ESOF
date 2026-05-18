import 'package:flutter_test/flutter_test.dart';
import 'package:smart_byte/models/recipe.dart';
import 'package:smart_byte/utils/pantry_index.dart';
import 'package:smart_byte/utils/recipe_recommendation.dart';

final _ref = DateTime(2026, 5, 15);

String _isoDate(int daysFromRef) {
  final d = _ref.add(Duration(days: daysFromRef));
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

Map<String, dynamic> _food(String typeId, {String? expiryDate}) => {
      'ingredientTypeId': typeId,
      if (expiryDate != null) 'expiryDate': expiryDate,
    };

Recipe _recipe(String id, List<String> typeIds) => Recipe(
      id: id,
      title: id,
      description: '',
      difficulty: 'medio',
      estimatedTime: '30 min',
      portions: 2,
      ingredients: typeIds
          .map((t) => RecipeIngredient(ingredientTypeId: t))
          .toList(growable: false),
      steps: const [],
    );

void main() {
  group('buildPantryIndexFromFoodDocs', () {
    test('excludes expired items', () {
      final index = buildPantryIndexFromFoodDocs(
        [_food('milk', expiryDate: _isoDate(-1))],
        referenceDate: _ref,
      );
      expect(index.has('milk'), isFalse);
    });

    test('keeps minimum daysLeft for duplicate types', () {
      final index = buildPantryIndexFromFoodDocs(
        [
          _food('egg', expiryDate: _isoDate(10)),
          _food('egg', expiryDate: _isoDate(1)),
        ],
        referenceDate: _ref,
      );
      expect(index.entryFor('egg')?.daysLeft, 1);
    });

    test('includes items without expiry', () {
      final index = buildPantryIndexFromFoodDocs(
        [_food('salt')],
        referenceDate: _ref,
      );
      expect(index.has('salt'), isTrue);
      expect(index.entryFor('salt')?.daysLeft, isNull);
    });
  });

  group('scoreRecipe', () {
    test('3/5 match with no urgent items', () {
      final pantry = buildPantryIndexFromFoodDocs(
        [
          _food('a'),
          _food('b'),
          _food('c', expiryDate: _isoDate(10)),
        ],
        referenceDate: _ref,
      );
      final result = scoreRecipe(
        _recipe('r', ['a', 'b', 'c', 'd', 'e']),
        pantry,
      );

      expect(result.matchedCount, 3);
      expect(result.missingCount, 2);
      expect(result.expiringMatchCount, 0);
      expect(result.score, 30);
    });

    test('applies urgency bonus for item expiring tomorrow', () {
      final pantry = buildPantryIndexFromFoodDocs(
        [
          _food('a', expiryDate: _isoDate(10)),
          _food('b', expiryDate: _isoDate(1)),
        ],
        referenceDate: _ref,
      );
      final result = scoreRecipe(_recipe('r', ['a', 'b']), pantry);

      // 10 + 10 + 80
      expect(result.score, 100);
      expect(result.expiringMatchCount, 1);
    });

    test('expired pantry item does not count as match', () {
      final pantry = buildPantryIndexFromFoodDocs(
        [_food('a', expiryDate: _isoDate(-2))],
        referenceDate: _ref,
      );
      final result = scoreRecipe(_recipe('r', ['a']), pantry);

      expect(result.matchedCount, 0);
      expect(result.missingCount, 1);
      expect(result.score, 0);
    });

    test('daysLeft 4 gives overlap only, no urgency bonus', () {
      final pantry = buildPantryIndexFromFoodDocs(
        [_food('a', expiryDate: _isoDate(4))],
        referenceDate: _ref,
      );
      final result = scoreRecipe(_recipe('r', ['a']), pantry);

      expect(result.matchedCount, 1);
      expect(result.expiringMatchCount, 0);
      expect(result.score, 10);
    });

    test('counts expiring today with full urgency bonus', () {
      final pantry = buildPantryIndexFromFoodDocs(
        [_food('a', expiryDate: _isoDate(0))],
        referenceDate: _ref,
      );
      final result = scoreRecipe(_recipe('r', ['a']), pantry);

      expect(result.expiringMatchCount, 1);
      expect(result.score, 110);
    });
  });

  group('rankRecipes', () {
    test('sorts by score desc then missing asc', () {
      final pantry = buildPantryIndexFromFoodDocs(
        [
          _food('a', expiryDate: _isoDate(1)),
          _food('b'),
          _food('c'),
        ],
        referenceDate: _ref,
      );

      final ranked = rankRecipes(
        [
          _recipe('low', ['a', 'x', 'y']),
          _recipe('high', ['a', 'b']),
          _recipe('tie_missing', ['a', 'b', 'z']),
        ],
        pantry,
      );

      expect(ranked.map((e) => e.recipe.id).toList(), ['high', 'tie_missing', 'low']);
    });

    test('tie on score and missing sorts by title', () {
      final pantry = buildPantryIndexFromFoodDocs([], referenceDate: _ref);
      final ranked = rankRecipes(
        [
          _recipe('zebra', []),
          _recipe('alpha', []),
        ],
        pantry,
      );

      expect(ranked.map((e) => e.recipe.id).toList(), ['alpha', 'zebra']);
    });
  });
}
