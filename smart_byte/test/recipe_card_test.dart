import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_byte/models/recipe.dart';
import 'package:smart_byte/widgets/recipe_card.dart';

const _recipe = Recipe(
  id: 'omelete',
  title: 'Omelete de queijo',
  description: 'Omelete simples e rápida.',
  difficulty: 'facil',
  estimatedTime: '10 min',
  portions: 1,
  ingredients: [],
  steps: [],
);

const _customRecipe = Recipe(
  id: 'minha-omelete',
  title: 'A minha omelete',
  description: 'Versão personalizada.',
  difficulty: 'medio',
  estimatedTime: '12 min',
  portions: 2,
  ingredients: [],
  steps: [],
  source: 'custom',
  ownerId: 'u1',
);

Widget _harness(Widget child) {
  return MaterialApp(
    home: Scaffold(
      body: SizedBox(width: 240, height: 320, child: child),
    ),
  );
}

void main() {
  group('RecipeCard', () {
    setUp(() {
      final binding = TestWidgetsFlutterBinding.ensureInitialized();
      binding.platformDispatcher.implicitView!.physicalSize =
          const Size(1200, 1800);
      binding.platformDispatcher.implicitView!.devicePixelRatio = 1.0;
    });

    testWidgets('renders title, difficulty, time and portions', (tester) async {
      await tester.pumpWidget(_harness(const RecipeCard(recipe: _recipe)));
      await tester.pumpAndSettle();

      expect(find.text('Omelete de queijo'), findsOneWidget);
      expect(find.text('Fácil'), findsOneWidget);
      expect(find.text('10 min'), findsOneWidget);
      expect(find.text('1 porções'), findsOneWidget);
    });

    testWidgets('shows fastfood placeholder when no image is provided',
        (tester) async {
      await tester.pumpWidget(_harness(const RecipeCard(recipe: _recipe)));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.fastfood), findsOneWidget);
    });

    testWidgets('shows a Personalizada pill when recipe is custom', (tester) async {
      await tester.pumpWidget(_harness(const RecipeCard(recipe: _customRecipe)));
      await tester.pumpAndSettle();
      expect(find.text('Personalizada'), findsOneWidget);
    });

    testWidgets('invokes onTap when the card is tapped', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _harness(
          RecipeCard(recipe: _recipe, onTap: () => taps += 1),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(RecipeCard));
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets('does not crash when onTap is null and the card is tapped',
        (tester) async {
      await tester.pumpWidget(_harness(const RecipeCard(recipe: _recipe)));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(RecipeCard));
      await tester.pumpAndSettle();
      expect(find.byType(RecipeCard), findsOneWidget);
    });
  });
}
