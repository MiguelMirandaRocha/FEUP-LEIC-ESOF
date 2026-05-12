import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('recipes seed has valid schema and ordered steps', () async {
    final recipesJson = File('lib/db_recipes/recipes.json');
    expect(await recipesJson.exists(), true);

    final raw = await recipesJson.readAsString();
    final decoded = jsonDecode(raw);
    expect(decoded, isA<List>());

    final recipes = decoded as List;
    expect(recipes.length, greaterThanOrEqualTo(10));

    const allowedDifficulty = {'facil', 'medio', 'dificil'};
    final ids = <String>{};

    for (final r in recipes) {
      expect(r, isA<Map>());
      final m = (r as Map).cast<String, dynamic>();

      final id = (m['id'] ?? '').toString().trim();
      final title = (m['title'] ?? '').toString().trim();
      final description = (m['description'] ?? '').toString().trim();
      final difficulty = (m['difficulty'] ?? '').toString().trim();
      final estimatedTime = (m['estimatedTime'] ?? '').toString().trim();
      final portions = m['portions'];

      expect(id, isNotEmpty, reason: 'Recipe missing id');
      expect(ids.add(id), true, reason: 'Duplicate recipe id: $id');

      expect(title, isNotEmpty, reason: 'Recipe[$id] missing title');
      expect(description, isNotEmpty, reason: 'Recipe[$id] missing description');
      expect(allowedDifficulty.contains(difficulty), true,
          reason: 'Recipe[$id] invalid difficulty: $difficulty');
      expect(estimatedTime, isNotEmpty, reason: 'Recipe[$id] missing estimatedTime');

      expect(portions is int || portions is num, true, reason: 'Recipe[$id] portions not numeric');
      final p = (portions as num).toInt();
      expect(p, greaterThan(0), reason: 'Recipe[$id] portions must be > 0');

      final ingredientTypeIds = (m['ingredientTypeIds'] as List?)
              ?.map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList() ??
          const <String>[];
      final ingredients = (m['ingredients'] as List?)
              ?.whereType<Map>()
              .map((e) => (e['ingredientTypeId'] ?? '').toString().trim())
              .where((e) => e.isNotEmpty)
              .toList() ??
          const <String>[];

      // New schema: prefer structured ingredients, but keep compat with old seeds.
      expect(
        ingredients.isNotEmpty || ingredientTypeIds.isNotEmpty,
        true,
        reason: 'Recipe[$id] must have ingredients or ingredientTypeIds',
      );

      final steps = (m['steps'] as List?)
              ?.map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList() ??
          const <String>[];
      expect(steps.length, greaterThanOrEqualTo(2),
          reason: 'Recipe[$id] should have at least 2 steps');
    }
  });
}

