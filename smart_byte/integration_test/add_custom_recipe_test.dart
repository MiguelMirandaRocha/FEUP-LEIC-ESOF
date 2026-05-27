import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    /// Creates a user-owned recipe using a bundled-catalog ingredient (search
    /// "porco"). Uses [ensureVisible] only for widgets inside scroll views, and
    /// taps autocomplete overlay items directly (they are already on screen).
    testWidgets(
      'User can create a custom recipe and see it in the catalog',
      (tester) async {
        await app.main();
        await tester.pumpAndSettle(const Duration(seconds: 5));
        await _maybeLogin(tester);

        expect(FirebaseAuth.instance.currentUser, isNotNull);

        // Navigate to Recipes tab (index 2).
        await tester.tap(find.byType(Tab).at(2));
        await tester.pumpAndSettle(const Duration(seconds: 2));

        await tester.tap(find.text('Criar receita'));
        await tester.pumpAndSettle(const Duration(seconds: 3));

        // --- Fill title and estimated time ---
        await tester.enterText(
          find.byType(TextField).at(0),
          'Receita teste (custom)',
        );
        await tester.enterText(find.byType(TextField).at(2), '5 min');

        tester.binding.focusManager.primaryFocus?.unfocus();
        await SystemChannels.textInput.invokeMethod('TextInput.hide');
        await tester.pumpAndSettle(const Duration(milliseconds: 500));

        // --- Open ingredient sheet ---
        final addIngredientBtn =
            find.widgetWithText(FilledButton, 'Adicionar').first;
        await tester.ensureVisible(addIngredientBtn);
        await tester.pumpAndSettle();
        await tester.tap(addIngredientBtn);
        await tester.pumpAndSettle(const Duration(seconds: 2));

        final sheet = find.byType(BottomSheet).last;

        final searchField = find.descendant(
          of: sheet,
          matching: find.byKey(const Key('ingredientSearchField')),
        );
        expect(searchField, findsOneWidget);
        await tester.ensureVisible(searchField);
        await tester.pumpAndSettle(const Duration(milliseconds: 300));

        // Type to trigger autocomplete options.
        await tester.enterText(searchField, 'porco');
        await tester.pumpAndSettle(const Duration(seconds: 3));

        // Autocomplete options live in an Overlay — tap directly without
        // ensureVisible (which can confuse the scrollable ancestor lookup and
        // accidentally dismiss the dropdown).
        final porcoOption = find.textContaining('Porco');
        expect(
          porcoOption.evaluate().isNotEmpty,
          isTrue,
          reason: 'Autocomplete should show at least one "Porco" option from the catalog.',
        );
        await tester.tap(porcoOption.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));

        // Dismiss keyboard so the confirm button is accessible.
        tester.binding.focusManager.primaryFocus?.unfocus();
        await SystemChannels.textInput.invokeMethod('TextInput.hide');
        await tester.pumpAndSettle(const Duration(milliseconds: 500));

        // --- Confirm ingredient inside the sheet ---
        final confirmBtn = find.descendant(
          of: sheet,
          matching: find.byKey(const Key('sheetConfirmAddButton')),
        );
        await tester.ensureVisible(confirmBtn);
        await tester.pumpAndSettle();
        await tester.tap(confirmBtn);
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // The amount/unit dialog should now be visible.
        expect(
          find.widgetWithText(FilledButton, 'OK').evaluate().isNotEmpty ||
              find.text('OK').evaluate().isNotEmpty,
          isTrue,
          reason: 'The ingredient quantity dialog should appear after sheet confirmation.',
        );
        await tester.tap(find.text('OK').first);
        await tester.pumpAndSettle(const Duration(seconds: 1));

        tester.binding.focusManager.primaryFocus?.unfocus();
        await tester.pumpAndSettle(const Duration(milliseconds: 300));

        // --- Fill the first step field ---
        // Find the step text field by its hint text to avoid fragile index
        // based lookup (the number of TextFields varies based on ingredients).
        final stepField = find.byWidgetPredicate(
          (w) => w is TextField && w.decoration?.hintText == 'Descreve o passo...',
        );
        await tester.ensureVisible(stepField.first);
        await tester.pumpAndSettle();
        await tester.enterText(stepField.first, 'Passo 1');

        tester.binding.focusManager.primaryFocus?.unfocus();
        await tester.pumpAndSettle(const Duration(milliseconds: 300));

        // --- Save the recipe ---
        final saveBtn = find.text('Guardar receita');
        await tester.ensureVisible(saveBtn);
        await tester.pumpAndSettle();
        await tester.tap(saveBtn);
        await tester.pumpAndSettle(const Duration(seconds: 8));

        // Poll for the recipe card to appear in the catalog.
        var found = false;
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(seconds: 1));
          if (find.text('Receita teste (custom)').evaluate().isNotEmpty) {
            found = true;
            break;
          }
        }
        expect(found, isTrue);
        expect(find.byType(RecipeCard), findsWidgets);
      },
      timeout: const Timeout(Duration(minutes: 8)),
    );
  });
}
