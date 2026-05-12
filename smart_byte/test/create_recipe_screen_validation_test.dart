import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_byte/models/ingredient_type.dart';
import 'package:smart_byte/screens/create_recipe_screen.dart';

Widget _harness(Widget child) => MaterialApp(home: child);

void main() {
  testWidgets('CreateRecipeScreen blocks save when missing ingredients', (tester) async {
    final catalog = <IngredientType>[
      const IngredientType(
        id: '1',
        namePt: 'Leite',
        nameEn: 'Milk',
        tagId: 9,
        units: 'ml',
      ),
    ];

    var saved = false;
    await tester.pumpWidget(
      _harness(
        CreateRecipeScreen(
          userIdOverride: 'u1',
          ingredientCatalogStream: Stream.value(catalog),
          onSaveRecipe: (_) async => saved = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Minha receita'); // title
    // Fill a few more fields so we don't fail on other required inputs.
    for (var i = 1; i < 4; i++) {
      if (fields.evaluate().length <= i) break;
      await tester.enterText(fields.at(i), i == 2 ? '20 min' : 'x');
    }

    final saveButton = find.byType(FilledButton).last;
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(saved, isFalse);
    // We only assert that the screen did not call the save callback.
  });
}

