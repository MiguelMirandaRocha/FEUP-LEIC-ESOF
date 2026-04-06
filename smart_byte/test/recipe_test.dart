import 'package:flutter_test/flutter_test.dart';
import 'package:smart_byte/models/recipe.dart';

void main() {
  group('Recipe Unit Tests', () {
    test('fromJson parses correctly with all fields present', () {
      final json = {
        'label': 'Test Recipe',
        'image': 'https://example.com/image.jpg',
        'source': 'Test Source',
        'url': 'https://example.com/recipe',
        'ingredientLines': ['1 cup water', '2 cups flour'],
        'calories': 500.5,
        'totalTime': 45.0,
      };

      final recipe = Recipe.fromJson(json);

      expect(recipe.label, 'Test Recipe');
      expect(recipe.image, 'https://example.com/image.jpg');
      expect(recipe.source, 'Test Source');
      expect(recipe.url, 'https://example.com/recipe');
      expect(recipe.ingredientLines.length, 2);
      expect(recipe.ingredientLines[0], '1 cup water');
      expect(recipe.calories, 500.5);
      expect(recipe.totalTime, 45.0);
    });

    test('fromJson handles missing fields with default values', () {
      final json = <String, dynamic>{};

      final recipe = Recipe.fromJson(json);

      expect(recipe.label, 'Unknown Recipe');
      expect(recipe.image, '');
      expect(recipe.source, 'Unknown Source');
      expect(recipe.url, '');
      expect(recipe.ingredientLines, isEmpty);
      expect(recipe.calories, 0.0);
      expect(recipe.totalTime, 0.0);
    });

    test('fromJson handles int values for double fields', () {
      final json = {
        'calories': 500,
        'totalTime': 45,
      };

      final recipe = Recipe.fromJson(json);

      expect(recipe.calories, 500.0);
      expect(recipe.totalTime, 45.0);
    });
  });
}
