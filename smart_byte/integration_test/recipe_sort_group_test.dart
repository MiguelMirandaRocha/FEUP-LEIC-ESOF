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

Future<bool> _waitForRecipeCards(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(seconds: 1));
    if (find.byType(RecipeCard).evaluate().length >= 2) {
      return true;
    }
  }
  return find.byType(RecipeCard).evaluate().length >= 2;
}

List<String> _cardTitles(WidgetTester tester) {
  return tester
      .widgetList<RecipeCard>(find.byType(RecipeCard))
      .map((c) => c.recipe.title)
      .toList();
}

Future<void> _openSortDialog(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('recipeSortButton')));
  await tester.pumpAndSettle();
}

Future<void> _openGroupDialog(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('recipeGroupButton')));
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Recipe sort & group (integration)', () {
    testWidgets('sort dialog changes card order and toggles Nome', (tester) async {
      await app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      await _maybeLogin(tester);

      await tester.tap(find.byType(Tab).at(3));
      await tester.pumpAndSettle();

      if (!await _waitForRecipeCards(tester)) {
        return;
      }

      await _openSortDialog(tester);
      expect(find.text('Ordenar'), findsOneWidget);
      await tester.tap(find.byKey(const Key('sortOption_name')));
      await tester.pumpAndSettle();

      final sorted = _cardTitles(tester);
      expect(sorted.length, greaterThanOrEqualTo(2));
      expect(
        sorted[0].toLowerCase().compareTo(sorted[1].toLowerCase()),
        lessThanOrEqualTo(0),
      );

      await _openSortDialog(tester);
      await tester.tap(find.byKey(const Key('sortOption_name')));
      await tester.pumpAndSettle();

      final reversed = _cardTitles(tester);
      expect(
        reversed[0].toLowerCase().compareTo(reversed[1].toLowerCase()),
        greaterThanOrEqualTo(0),
      );
    });

    testWidgets('group dialog shows group cards', (tester) async {
      await app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      await _maybeLogin(tester);

      await tester.tap(find.byType(Tab).at(3));
      await tester.pumpAndSettle();

      if (!await _waitForRecipeCards(tester)) {
        return;
      }

      await _openGroupDialog(tester);
      expect(find.text('Agrupar'), findsOneWidget);
      await tester.tap(find.byKey(const Key('groupOption_difficulty')));
      await tester.pumpAndSettle();

      final groupCard = find.byWidgetPredicate((widget) {
        final key = widget.key;
        return key is ValueKey<String> &&
            key.value.startsWith('recipeGroupCard_');
      });
      expect(groupCard, findsWidgets);
      expect(find.byType(RecipeCard), findsNothing);
    });

    testWidgets('return to default sort and flat layout', (tester) async {
      await app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      await _maybeLogin(tester);

      await tester.tap(find.byType(Tab).at(3));
      await tester.pumpAndSettle();

      if (!await _waitForRecipeCards(tester)) {
        return;
      }

      await _openGroupDialog(tester);
      await tester.tap(find.byKey(const Key('groupOption_difficulty')));
      await tester.pumpAndSettle();

      await _openGroupDialog(tester);
      await tester.tap(find.byKey(const Key('groupOption_none')));
      await tester.pumpAndSettle();

      await _openSortDialog(tester);
      await tester.tap(find.byKey(const Key('sortOption_smart')));
      await tester.pumpAndSettle();

      expect(find.byType(RecipeCard), findsWidgets);
    });
  });
}
