import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_byte/models/recipe.dart';
import 'package:smart_byte/screens/recipe_suggestions_screen.dart';
import 'package:smart_byte/widgets/recipe_card.dart';

Widget _harness(Widget child) => MaterialApp(home: child);

Recipe _recipe({
  required String id,
  required String title,
  String difficulty = 'medio',
  String estimatedTime = '30 min',
  int portions = 2,
  List<String> typeIds = const [],
  String? source,
}) {
  return Recipe(
    id: id,
    title: title,
    description: '',
    difficulty: difficulty,
    estimatedTime: estimatedTime,
    portions: portions,
    ingredients: typeIds
        .map((t) => RecipeIngredient(ingredientTypeId: t))
        .toList(growable: false),
    steps: const [],
    source: source,
  );
}

Future<void> _openSortDialog(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('recipeSortButton')));
  await tester.pumpAndSettle();
  expect(find.text('Ordenar'), findsOneWidget);
}

Future<void> _openGroupDialog(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('recipeGroupButton')));
  await tester.pumpAndSettle();
  expect(find.text('Agrupar'), findsOneWidget);
}

Future<void> _tapSortOption(WidgetTester tester, String categoryName) async {
  await tester.tap(find.byKey(Key('sortOption_$categoryName')));
  await tester.pumpAndSettle();
}

Future<void> _tapGroupOption(WidgetTester tester, String modeName) async {
  await tester.tap(find.byKey(Key('groupOption_$modeName')));
  await tester.pumpAndSettle();
}

List<String> _cardTitles(WidgetTester tester) {
  return tester
      .widgetList<RecipeCard>(find.byType(RecipeCard))
      .map((c) => c.recipe.title)
      .toList();
}

void main() {
  group('RecipeSuggestionsScreen sort & group', () {
    testWidgets('shows sort and group icon buttons', (tester) async {
      final recipes = [
        _recipe(id: 'a', title: 'Alpha'),
        _recipe(id: 'b', title: 'Beta'),
      ];

      await tester.pumpWidget(
        _harness(
          RecipeSuggestionsScreen(
            userIdStream: Stream<String?>.value('u1').asBroadcastStream(),
            recipesStream: (_) => Stream<List<Recipe>>.value(recipes),
            pantryStream: (_) => Stream<List<Map<String, dynamic>>>.value(const []),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('recipeSortButton')), findsOneWidget);
      expect(find.byKey(const Key('recipeGroupButton')), findsOneWidget);
      expect(find.byType(RecipeCard), findsNWidgets(2));
    });

    testWidgets('sort Nome reorders recipe cards A–Z', (tester) async {
      final recipes = [
        _recipe(id: 'z', title: 'Zebra'),
        _recipe(id: 'a', title: 'Alpha'),
        _recipe(id: 'm', title: 'Mango'),
      ];

      await tester.pumpWidget(
        _harness(
          RecipeSuggestionsScreen(
            userIdStream: Stream<String?>.value('u1').asBroadcastStream(),
            recipesStream: (_) => Stream<List<Recipe>>.value(recipes),
            pantryStream: (_) => Stream<List<Map<String, dynamic>>>.value(const []),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _openSortDialog(tester);
      await _tapSortOption(tester, 'name');

      expect(_cardTitles(tester), ['Alpha', 'Mango', 'Zebra']);
    });

    testWidgets('tapping Tempo again toggles to slowest first', (tester) async {
      final recipes = [
        _recipe(id: 'slow', title: 'Slow', estimatedTime: '60 min'),
        _recipe(id: 'fast', title: 'Fast', estimatedTime: '5 min'),
        _recipe(id: 'mid', title: 'Mid', estimatedTime: '30 min'),
      ];

      await tester.pumpWidget(
        _harness(
          RecipeSuggestionsScreen(
            userIdStream: Stream<String?>.value('u1').asBroadcastStream(),
            recipesStream: (_) => Stream<List<Recipe>>.value(recipes),
            pantryStream: (_) => Stream<List<Map<String, dynamic>>>.value(const []),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _openSortDialog(tester);
      await _tapSortOption(tester, 'time');
      expect(_cardTitles(tester), ['Fast', 'Mid', 'Slow']);

      await _openSortDialog(tester);
      await _tapSortOption(tester, 'time');
      expect(_cardTitles(tester), ['Slow', 'Mid', 'Fast']);
    });

    testWidgets('group by difficulty shows group cards then drills in',
        (tester) async {
      final recipes = [
        _recipe(id: 'e', title: 'Easy Dish', difficulty: 'facil'),
        _recipe(id: 'h', title: 'Hard Dish', difficulty: 'dificil'),
      ];

      await tester.pumpWidget(
        _harness(
          RecipeSuggestionsScreen(
            userIdStream: Stream<String?>.value('u1').asBroadcastStream(),
            recipesStream: (_) => Stream<List<Recipe>>.value(recipes),
            pantryStream: (_) => Stream<List<Map<String, dynamic>>>.value(const []),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _openGroupDialog(tester);
      await _tapGroupOption(tester, 'difficulty');

      expect(find.byKey(const Key('recipeGroupCard_Fácil')), findsOneWidget);
      expect(find.byKey(const Key('recipeGroupCard_Difícil')), findsOneWidget);
      expect(find.byType(RecipeCard), findsNothing);

      await tester.tap(find.byKey(const Key('recipeGroupCard_Fácil')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('recipeGroupBackButton')), findsOneWidget);
      expect(find.text('Easy Dish'), findsOneWidget);
      expect(find.text('Hard Dish'), findsNothing);

      await tester.tap(find.byKey(const Key('recipeGroupBackButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('recipeGroupCard_Fácil')), findsOneWidget);
      expect(find.byType(RecipeCard), findsNothing);
    });

    testWidgets('group by pantry readiness drills into Prontas', (tester) async {
      final recipes = [
        _recipe(id: 'ready', title: 'Ready Meal', typeIds: ['a', 'b']),
        _recipe(id: 'gap', title: 'Gap Meal', typeIds: ['a', 'b', 'c']),
      ];
      final pantry = [
        {'ingredientTypeId': 'a'},
        {'ingredientTypeId': 'b'},
      ];

      await tester.pumpWidget(
        _harness(
          RecipeSuggestionsScreen(
            userIdStream: Stream<String?>.value('u1').asBroadcastStream(),
            recipesStream: (_) => Stream<List<Recipe>>.value(recipes),
            pantryStream: (_) => Stream<List<Map<String, dynamic>>>.value(pantry),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _openGroupDialog(tester);
      await _tapGroupOption(tester, 'pantryReadiness');

      expect(find.byKey(const Key('recipeGroupCard_Prontas')), findsOneWidget);
      await tester.tap(find.byKey(const Key('recipeGroupCard_Prontas')));
      await tester.pumpAndSettle();

      expect(find.text('Ready Meal'), findsOneWidget);
      expect(find.text('Gap Meal'), findsNothing);
    });

    testWidgets('search then sort only reorders visible recipes', (tester) async {
      final recipes = [
        _recipe(id: 'z', title: 'Zebra Soup'),
        _recipe(id: 'a', title: 'Alpha Soup'),
        _recipe(id: 'o', title: 'Other'),
      ];

      await tester.pumpWidget(
        _harness(
          RecipeSuggestionsScreen(
            userIdStream: Stream<String?>.value('u1').asBroadcastStream(),
            recipesStream: (_) => Stream<List<Recipe>>.value(recipes),
            pantryStream: (_) => Stream<List<Map<String, dynamic>>>.value(const []),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(SearchBar), 'soup');
      await tester.pumpAndSettle();

      await _openSortDialog(tester);
      await _tapSortOption(tester, 'name');

      expect(_cardTitles(tester), ['Alpha Soup', 'Zebra Soup']);
      expect(find.text('Other'), findsNothing);
    });

    testWidgets('inside group sort Nome applies within the group', (tester) async {
      final recipes = [
        _recipe(id: 'z', title: 'Zebra Easy', difficulty: 'facil'),
        _recipe(id: 'a', title: 'Alpha Easy', difficulty: 'facil'),
        _recipe(id: 'm', title: 'Mango Mid', difficulty: 'medio'),
      ];

      await tester.pumpWidget(
        _harness(
          RecipeSuggestionsScreen(
            userIdStream: Stream<String?>.value('u1').asBroadcastStream(),
            recipesStream: (_) => Stream<List<Recipe>>.value(recipes),
            pantryStream: (_) => Stream<List<Map<String, dynamic>>>.value(const []),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _openGroupDialog(tester);
      await _tapGroupOption(tester, 'difficulty');
      await tester.tap(find.byKey(const Key('recipeGroupCard_Fácil')));
      await tester.pumpAndSettle();

      await _openSortDialog(tester);
      await _tapSortOption(tester, 'name');

      expect(_cardTitles(tester), ['Alpha Easy', 'Zebra Easy']);
    });

    testWidgets('group by ratings shows buckets from ratings stream',
        (tester) async {
      final recipes = [
        _recipe(id: 'top', title: 'Top Rated'),
        _recipe(id: 'bottom', title: 'Low Rated'),
        _recipe(id: 'none', title: 'No Stars'),
      ];

      await tester.pumpWidget(
        _harness(
          RecipeSuggestionsScreen(
            userIdStream: Stream<String?>.value('u1').asBroadcastStream(),
            recipesStream: (_) => Stream<List<Recipe>>.value(recipes),
            pantryStream: (_) =>
                Stream<List<Map<String, dynamic>>>.value(const []),
            ratingsStream: (_) => Stream<Map<String, int>>.value({
              'global_top': 5,
              'global_bottom': 2,
            }),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _openGroupDialog(tester);
      await _tapGroupOption(tester, 'ratings');

      expect(
        find.byKey(const Key('recipeGroupCard_5 estrelas')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('recipeGroupCard_2 estrelas')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('recipeGroupCard_Sem avaliação')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('recipeGroupCard_5 estrelas')));
      await tester.pumpAndSettle();
      expect(find.text('Top Rated'), findsOneWidget);
      expect(find.text('Low Rated'), findsNothing);
    });
  });
}
