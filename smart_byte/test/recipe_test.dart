import 'package:flutter_test/flutter_test.dart';
import 'package:smart_byte/models/recipe.dart';

void main() {
  group('Recipe model', () {
    test('stores required fields and exposes ingredientTypeIds', () {
      const r = Recipe(
        id: 'r1',
        title: 'Test',
        description: 'Desc',
        difficulty: 'facil',
        estimatedTime: '10 min',
        portions: 2,
        ingredients: [
          RecipeIngredient(ingredientTypeId: '1', amount: 2, unit: 'un'),
          RecipeIngredient(ingredientTypeId: '2', amount: 100, unit: 'g'),
        ],
        steps: ['Step 1'],
      );

      expect(r.id, 'r1');
      expect(r.title, 'Test');
      expect(r.description, 'Desc');
      expect(r.difficulty, 'facil');
      expect(r.estimatedTime, '10 min');
      expect(r.portions, 2);
      expect(r.ingredients.length, 2);
      expect(r.ingredientTypeIds, ['1', '2']);
      expect(r.steps, ['Step 1']);
      expect(r.image, isNull);
    });

    test('ingredientTypeIds skips empty FK strings', () {
      const r = Recipe(
        id: 'r2',
        title: 't',
        description: '',
        difficulty: 'medio',
        estimatedTime: '',
        portions: 0,
        ingredients: [
          RecipeIngredient(ingredientTypeId: ''),
          RecipeIngredient(ingredientTypeId: '7'),
          RecipeIngredient(ingredientTypeId: ''),
          RecipeIngredient(ingredientTypeId: '8'),
        ],
        steps: [],
      );

      expect(r.ingredientTypeIds, ['7', '8']);
    });
  });

  group('RecipeIngredient.fromJson', () {
    test('parses numeric amount and trims unit/note', () {
      final ing = RecipeIngredient.fromJson(<String, dynamic>{
        'ingredientTypeId': ' 153 ',
        'amount': 2,
        'unit': '  un ',
        'note': '  em pedaços ',
      });

      expect(ing.ingredientTypeId, '153');
      expect(ing.amount, 2.0);
      expect(ing.unit, 'un');
      expect(ing.note, 'em pedaços');
    });

    test('parses string amount via tryParse', () {
      final ing = RecipeIngredient.fromJson(<String, dynamic>{
        'ingredientTypeId': '12',
        'amount': '0.5',
        'unit': 'kg',
      });
      expect(ing.amount, 0.5);
      expect(ing.unit, 'kg');
      expect(ing.note, isNull);
    });

    test('returns null amount when not parseable; null unit/note when empty', () {
      final ing = RecipeIngredient.fromJson(<String, dynamic>{
        'ingredientTypeId': '12',
        'amount': null,
        'unit': '',
        'note': '   ',
      });
      expect(ing.amount, isNull);
      expect(ing.unit, isNull);
      expect(ing.note, isNull);
    });

    test('falls back to empty id when ingredientTypeId missing', () {
      final ing = RecipeIngredient.fromJson(const <String, dynamic>{});
      expect(ing.ingredientTypeId, '');
      expect(ing.amount, isNull);
      expect(ing.unit, isNull);
      expect(ing.note, isNull);
    });

    test('toJson round-trip preserves fields', () {
      const ing = RecipeIngredient(
        ingredientTypeId: '42',
        amount: 1.5,
        unit: 'L',
        note: 'morno',
      );
      final json = ing.toJson();
      final parsed = RecipeIngredient.fromJson(json);
      expect(parsed.ingredientTypeId, ing.ingredientTypeId);
      expect(parsed.amount, ing.amount);
      expect(parsed.unit, ing.unit);
      expect(parsed.note, ing.note);
    });
  });
}
