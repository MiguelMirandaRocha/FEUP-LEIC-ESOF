import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_byte/models/recipe.dart';
import 'package:smart_byte/screens/recipe_suggestions_screen.dart';
import 'package:smart_byte/widgets/recipe_card.dart';

Widget _harness(Widget child) => MaterialApp(home: child);

void main() {
  testWidgets('RecipeSuggestionsScreen merges global + custom recipes', (tester) async {
    final recipes = <Recipe>[
      const Recipe(
        id: 'r1',
        title: 'Global A',
        description: '',
        difficulty: 'facil',
        estimatedTime: '10 min',
        portions: 1,
        ingredients: [],
        steps: [],
        source: 'global',
      ),
      const Recipe(
        id: 'r2',
        title: 'Custom B',
        description: '',
        difficulty: 'medio',
        estimatedTime: '15 min',
        portions: 2,
        ingredients: [],
        steps: [],
        source: 'custom',
        ownerId: 'u1',
      ),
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

    expect(find.byType(RecipeCard), findsNWidgets(2));
    expect(find.text('Global A'), findsOneWidget);
    expect(find.text('Custom B'), findsOneWidget);
  });
}

