import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:smart_byte/main.dart' as app;
import 'package:smart_byte/widgets/recipe_card.dart';

Future<void> _maybeLogin(WidgetTester tester) async {
  final authFields = find.byType(TextFormField);
  if (authFields.evaluate().isEmpty) return;

  final loginButton = find.descendant(
    of: find.byType(ElevatedButton),
    matching: find.text('Entrar'),
  );

  final email = dotenv.env['TEST_EMAIL'] ?? 'fallback@example.com';
  final password = dotenv.env['TEST_PASSWORD'] ?? 'fallback_pass';

  await tester.enterText(authFields.at(0), email);
  await tester.enterText(authFields.at(1), password);
  await tester.tap(loginButton.first);
  await tester.pumpAndSettle(const Duration(seconds: 8));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Custom recipe (integration)', () {
    testWidgets('User can create a custom recipe and see it in the catalog',
        (tester) async {
      await app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await _maybeLogin(tester);

      expect(FirebaseAuth.instance.currentUser, isNotNull);

      // Go to Receitas tab (index 2).
      await tester.tap(find.byType(Tab).at(2));
      await tester.pumpAndSettle();

      // Open create recipe.
      await tester.tap(find.text('Criar receita'));
      await tester.pumpAndSettle();

      // Fill minimal fields.
      await tester.enterText(find.byType(TextField).at(0), 'Receita teste (custom)');
      await tester.enterText(find.byType(TextField).at(2), '5 min');

      // Add ingredient: open bottom sheet, create a custom ingredient, then add it.
      await tester.tap(find.text('Adicionar'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Criar ingrediente personalizado'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'Ingrediente teste');
      await tester.enterText(find.byType(TextField).at(1), 'Test ingredient');
      await tester.enterText(find.byType(TextField).at(2), 'un');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle(const Duration(seconds: 4));

      // Close bottom sheet and reopen so catalog refreshes.
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Adicionar'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Ingrediente teste');
      await tester.pumpAndSettle();

      // Pick the first autocomplete option.
      final option = find.byType(ListTile).first;
      if (option.evaluate().isNotEmpty) {
        await tester.tap(option);
        await tester.pumpAndSettle();
      }

      await tester.tap(find.text('Adicionar'));
      await tester.pumpAndSettle();

      // Ingredient detail dialog: just confirm OK.
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Add at least one step.
      await tester.enterText(find.byType(TextField).last, 'Passo 1');

      // Save.
      await tester.tap(find.text('Guardar receita'));
      await tester.pumpAndSettle(const Duration(seconds: 6));

      // Back in catalog; recipe should be visible (eventually).
      var found = false;
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(seconds: 1));
        if (find.text('Receita teste (custom)').evaluate().isNotEmpty) {
          found = true;
          break;
        }
      }
      expect(found, isTrue);

      // Also expect at least one recipe card rendered.
      expect(find.byType(RecipeCard), findsWidgets);
    });
  });
}

