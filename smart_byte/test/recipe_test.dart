import 'package:flutter_test/flutter_test.dart';
import 'package:smart_byte/models/recipe.dart';

void main() {
  group('Recipe Unit Tests', () {
    test('Recipe model stores required fields', () {
      const r = Recipe(
        id: 'r1',
        title: 'Test',
        description: 'Desc',
        difficulty: 'facil',
        estimatedTime: '10 min',
        portions: 2,
        ingredientTypeIds: ['1', '2'],
        steps: ['Step 1'],
      );

      expect(r.id, 'r1');
      expect(r.title, 'Test');
      expect(r.ingredientTypeIds, ['1', '2']);
    });
  });
}
