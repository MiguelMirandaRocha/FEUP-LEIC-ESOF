import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('recipes seed ingredientTypeIds exist in ingredient_types.csv', () async {
    final ingredientsCsv = File('lib/db_ingredient/ingredient_types.csv');
    final recipesJson = File('lib/db_recipes/recipes.json');

    expect(await ingredientsCsv.exists(), true);
    expect(await recipesJson.exists(), true);

    final csvRaw = await ingredientsCsv.readAsString();
    final lines = const LineSplitter().convert(csvRaw);
    expect(lines.length, greaterThan(1));

    final header = lines.first.split(',');
    final idIndex = header.indexOf('id');
    expect(idIndex, isNonNegative);

    final ingredientIds = <String>{};
    for (final line in lines.skip(1)) {
      if (line.trim().isEmpty) continue;
      final cols = line.split(',');
      if (cols.length <= idIndex) continue;
      final id = cols[idIndex].trim();
      if (id.isNotEmpty) ingredientIds.add(id);
    }
    expect(ingredientIds, isNotEmpty);

    final raw = await recipesJson.readAsString();
    final decoded = jsonDecode(raw);
    expect(decoded, isA<List>());

    final recipes = decoded as List;
    for (final r in recipes) {
      expect(r, isA<Map>());
      final m = r as Map;
      final ingredients = (m['ingredients'] as List?)
              ?.whereType<Map>()
              .map((e) => (e['ingredientTypeId'] ?? '').toString().trim())
              .where((e) => e.isNotEmpty)
              .toList() ??
          const <String>[];
      final legacyIds =
          (m['ingredientTypeIds'] as List?)?.map((e) => e.toString()).toList() ??
              const <String>[];
      final ids = ingredients.isNotEmpty ? ingredients : legacyIds;
      for (final id in ids) {
        expect(
          ingredientIds.contains(id),
          true,
          reason: 'Missing ingredientTypeId=$id in ingredient_types.csv',
        );
      }
    }
  });
}

