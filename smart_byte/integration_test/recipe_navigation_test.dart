import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:smart_byte/main.dart' as app;
import 'package:smart_byte/screens/recipe_details_screen.dart';
import 'package:smart_byte/widgets/recipe_card.dart';

/// Best-effort login that mirrors the helper in `app_test.dart`. It is a no-op
/// when the AuthScreen is not on screen (e.g. the user is already signed in).
Future<void> _maybeLogin(WidgetTester tester) async {
  final authFields = find.byType(TextFormField);
  if (authFields.evaluate().isEmpty) return;

  final loginButton = find.descendant(
    of: find.byType(ElevatedButton),
    matching: find.text('Login'),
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

  group('Recipe navigation (integration)', () {
    testWidgets(
        'User can browse the catalog, open a recipe and return back',
        (tester) async {
      await app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      await _maybeLogin(tester);

      debugPrint('DEBUG: currentUser = ${FirebaseAuth.instance.currentUser}');
      expect(find.text('Scanner'), findsWidgets);

      // Receitas tab is index 3.
      await tester.tap(find.byType(Tab).at(3));
      await tester.pumpAndSettle();

      // Search bar from the recipes screen must be visible.
      expect(find.text('Search for recipes...'), findsOneWidget);

      // Wait for the Firestore stream to deliver its first snapshot. We poll
      // for up to ~12s before failing, so flaky CI networks have time to load.
      RecipeCard? firstCard;
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(seconds: 1));
        final cards = find.byType(RecipeCard);
        if (cards.evaluate().isNotEmpty) {
          firstCard = tester.widget<RecipeCard>(cards.first);
          break;
        }
      }

      expect(
        firstCard,
        isNotNull,
        reason:
            'No RecipeCard rendered. The Firestore `recipes` collection is likely empty '
            'or rules are not deployed.',
      );

      // Tap the first card and assert we navigated to the details screen.
      await tester.tap(find.byType(RecipeCard).first);
      await tester.pumpAndSettle(const Duration(seconds: 3));

      expect(find.byType(RecipeDetailsScreen), findsOneWidget);
      expect(
        find.text('Ingredientes (ordem de utilização)'),
        findsOneWidget,
      );
      expect(find.text('Passo-a-passo'), findsOneWidget);

      // The recipe title from the card should also appear in the details
      // screen (AppBar + body heading). Use the model we captured earlier.
      expect(find.text(firstCard!.recipe.title), findsWidgets);

      // Pop back to the list and ensure the search bar is visible again.
      final backButton = find.byTooltip('Back');
      if (backButton.evaluate().isNotEmpty) {
        await tester.tap(backButton.first);
      } else {
        // Fallback for platforms where the tooltip is localised.
        await tester.pageBack();
      }
      await tester.pumpAndSettle();

      expect(find.text('Search for recipes...'), findsOneWidget);
    });

    testWidgets('Live search filters recipes as the user types',
        (tester) async {
      await app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      await _maybeLogin(tester);

      // Receitas tab is index 3.
      await tester.tap(find.byType(Tab).at(3));
      await tester.pumpAndSettle();

      // Wait for at least one card to render before typing.
      var rendered = false;
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(seconds: 1));
        if (find.byType(RecipeCard).evaluate().isNotEmpty) {
          rendered = true;
          break;
        }
      }
      if (!rendered) {
        // Catalog empty — nothing to assert against, exit cleanly.
        return;
      }

      final initialCardCount = find.byType(RecipeCard).evaluate().length;
      expect(initialCardCount, greaterThan(0));

      // Use a query that almost certainly does not match any seeded recipe.
      await tester.enterText(
        find.byType(TextField).first,
        '___no_such_recipe_zzz___',
      );
      await tester.pumpAndSettle();

      expect(find.byType(RecipeCard), findsNothing);
      expect(find.text('Sem resultados para a tua pesquisa.'), findsOneWidget);

      // Clear and the cards should come back.
      final clearButton = find.byIcon(Icons.clear);
      if (clearButton.evaluate().isNotEmpty) {
        await tester.tap(clearButton.first);
      } else {
        await tester.enterText(find.byType(TextField).first, '');
      }
      await tester.pumpAndSettle();

      expect(find.byType(RecipeCard), findsWidgets);
    });
  });
}
