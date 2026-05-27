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

      // ── Navigate to Receitas tab (index 2) ──────────────────────────────
      await tester.tap(find.byType(Tab).at(2));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // ── Open create-recipe screen ────────────────────────────────────────
      await tester.tap(find.text('Criar receita'));
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // ── Fill mandatory fields ────────────────────────────────────────────
      // TextFields in CreateRecipeScreen:
      //   0 – Título, 1 – Descrição, 2 – Tempo estimado
      await tester.enterText(find.byType(TextField).at(0), 'Receita teste (custom)');
      await tester.enterText(find.byType(TextField).at(2), '5 min');

      // Unfocus text fields so the keyboard is not up when we try to find
      // the 'Adicionar' button. This avoids the keyboard resizing the viewport.
      tester.binding.focusManager.primaryFocus?.unfocus();
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      // ── Open ingredient bottom sheet ─────────────────────────────────────
      await tester.scrollUntilVisible(
        find.widgetWithText(FilledButton, 'Adicionar').first,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Adicionar').first);
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // ── Create a custom ingredient inside the same sheet ──────────────────
      await tester.tap(find.text('Criar ingrediente personalizado'));
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Dialog TextFields: 0 – Nome (PT), 1 – Nome (EN), 2 – Unidades
      await tester.enterText(find.byType(TextField).at(0), 'Ingrediente teste');
      await tester.enterText(find.byType(TextField).at(1), 'Test ingredient');
      await tester.enterText(find.byType(TextField).at(2), 'un');

      // Unfocus before tapping Guardar so keyboard doesn't push the dialog button out.
      tester.binding.focusManager.primaryFocus?.unfocus();
      await tester.pumpAndSettle(const Duration(milliseconds: 300));

      await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
      // Allow Firestore write + stream propagation + StatefulBuilder rebuild.
      await tester.pumpAndSettle(const Duration(seconds: 6));

      // ── Search for the ingredient in the still-open sheet ─────────────────
      final searchField = find.byKey(const Key('ingredientSearchField'));
      await tester.tap(searchField);
      await tester.pumpAndSettle();
      await tester.enterText(searchField, 'Ingrediente teste');
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Tap the autocomplete option.
      // displayStringForOption: '${namePt} — ${nameEn} (${units})'
      const expectedOption = 'Ingrediente teste — Test ingredient (un)';
      if (find.text(expectedOption).evaluate().isNotEmpty) {
        await tester.tap(find.text(expectedOption).first);
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }

      // Explicitly unfocus (dismisses keyboard) so the confirm button is exposed.
      tester.binding.focusManager.primaryFocus?.unfocus();
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // ── Tap the keyed confirm button ──────────────────────────────────────
      final confirmBtn = find.byKey(const Key('sheetConfirmAddButton'));
      await tester.pumpAndSettle();
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // ── Ingredient detail dialog → OK ─────────────────────────────────────
      if (find.text('OK').evaluate().isNotEmpty) {
        await tester.tap(find.text('OK').first);
        await tester.pumpAndSettle(const Duration(seconds: 1));
      }

      // ── Add a preparation step ────────────────────────────────────────────
      tester.binding.focusManager.primaryFocus?.unfocus();
      await tester.pumpAndSettle(const Duration(milliseconds: 300));

      final lastTextField = find.byType(TextField).last;
      await tester.ensureVisible(lastTextField);
      await tester.pumpAndSettle();
      await tester.enterText(lastTextField, 'Passo 1');

      // ── Save the recipe ───────────────────────────────────────────────────
      tester.binding.focusManager.primaryFocus?.unfocus();
      await tester.pumpAndSettle(const Duration(milliseconds: 300));

      final saveBtn = find.text('Guardar receita');
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle(const Duration(seconds: 6));

      // ── Back in catalog: poll for the recipe to appear ───────────────────
      var found = false;
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(seconds: 1));
        if (find.text('Receita teste (custom)').evaluate().isNotEmpty) {
          found = true;
          break;
        }
      }
      expect(found, isTrue);
      expect(find.byType(RecipeCard), findsWidgets);
    });
  });
}
