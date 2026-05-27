import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'package:smart_byte/models/ingredient_type.dart';
import 'package:smart_byte/models/recipe.dart';
import 'package:smart_byte/screens/recipe_details_screen.dart';
import 'package:smart_byte/services/user_ratings_service.dart';
import 'package:smart_byte/widgets/recipe_ingredient_pantry_row.dart';

import 'user_ratings_service_test.mocks.dart';

/// Minimal in-memory catalog used by the widget tests so we never touch
/// Firebase from `flutter test`.
const _fakeCatalog = <IngredientType>[
  IngredientType(
    id: '153',
    namePt: 'Ovos',
    nameEn: 'Eggs',
    tagId: 6,
    units: 'un',
  ),
  IngredientType(
    id: '149',
    namePt: 'Queijo Fresco',
    nameEn: 'Fresh Cheese',
    tagId: 5,
    units: 'g',
  ),
];

Widget _wrap(Widget child) {
  return MaterialApp(home: child);
}

/// Avoids touching real Firebase from widget tests (see [UserRatingsService]).
UserRatingsService _fakeRatingsService() {
  final mockAuth = MockFirebaseAuth();
  final mockUser = MockUser();
  when(mockUser.uid).thenReturn('recipe-details-test-uid');
  when(mockAuth.currentUser).thenReturn(mockUser);
  return UserRatingsService(
    firestore: FakeFirebaseFirestore(),
    auth: mockAuth,
  );
}

String _isoDateDaysFromNow(int days) {
  final d = DateTime.now().add(Duration(days: days));
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

Future<void> _pumpDetails(
  WidgetTester tester, {
  required Recipe recipe,
  List<IngredientType> catalog = _fakeCatalog,
  Stream<List<Map<String, dynamic>>>? pantryStream,
  Future<void> Function(String recipeId)? onDeleteCustomRecipe,
}) async {
  // Larger viewport keeps `ListView` content visible without extra scrolling.
  tester.view.physicalSize = const Size(1200, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    _wrap(
      RecipeDetailsScreen(
        recipe: recipe,
        ingredientCatalogLoader: () async => catalog,
        pantryStream: (pantryStream ??
                Stream<List<Map<String, dynamic>>>.value(const []))
            .asBroadcastStream(),
        ratingsService: _fakeRatingsService(),
        onDeleteCustomRecipe: onDeleteCustomRecipe,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

const _recipe = Recipe(
  id: 'omelete_de_queijo',
  title: 'Omelete de queijo',
  description: 'Omelete simples e rápida.',
  difficulty: 'facil',
  estimatedTime: '10 min',
  portions: 1,
  ingredients: [
    RecipeIngredient(ingredientTypeId: '153', amount: 2, unit: 'un'),
    RecipeIngredient(
      ingredientTypeId: '149',
      amount: 1,
      unit: 'un',
      note: 'em pedaços',
    ),
    // Unknown ID — should fall back to the raw FK in the rendered line.
    RecipeIngredient(ingredientTypeId: '999', amount: 0.5, unit: 'L'),
  ],
  steps: [
    'Bate os ovos numa taça.',
    'Aquece a frigideira e cozinha a omelete.',
  ],
);

void main() {
  group('RecipeDetailsScreen', () {
    testWidgets('renders recipe title, description and meta chips',
        (tester) async {
      await _pumpDetails(tester, recipe: _recipe);

      // Title appears both in AppBar and in the body heading.
      expect(find.text('Omelete de queijo'), findsWidgets);
      expect(find.text('Omelete simples e rápida.'), findsOneWidget);

      expect(find.widgetWithText(Chip, 'Dificuldade: facil'), findsOneWidget);
      expect(find.widgetWithText(Chip, 'Tempo: 10 min'), findsOneWidget);
      expect(find.widgetWithText(Chip, 'Porções: 1'), findsOneWidget);
    });

    testWidgets('renders structured ingredients with amount + unit and note',
        (tester) async {
      await _pumpDetails(tester, recipe: _recipe);

      expect(find.text('Ingredientes (ordem de utilização)'), findsOneWidget);
      expect(find.byType(RecipeIngredientPantryRow), findsNWidgets(3));
      // Integer amount keeps no trailing decimal.
      expect(find.textContaining('Ovos'), findsOneWidget);
      // Note is appended after an em-dash.
      expect(find.textContaining('Queijo Fresco'), findsOneWidget);
      expect(find.textContaining('em pedaços'), findsOneWidget);
      // Unknown FK falls back to printing the raw id.
      expect(find.textContaining('999'), findsOneWidget);
    });

    testWidgets('shows pantry status when ingredients are in pantry',
        (tester) async {
      await _pumpDetails(
        tester,
        recipe: _recipe,
        pantryStream: Stream<List<Map<String, dynamic>>>.value([
          {
            'ingredientTypeId': '153',
            'expiryDate': _isoDateDaysFromNow(1),
          },
        ]).asBroadcastStream(),
      );

      expect(find.text('1/3 na despensa'), findsOneWidget);
      expect(find.text('1 a expirar'), findsOneWidget);
      expect(find.text('Expira amanhã'), findsOneWidget);
      expect(find.text('Em falta'), findsNWidgets(2));
    });

    testWidgets('hides pantry status when pantry stream is empty',
        (tester) async {
      await _pumpDetails(
        tester,
        recipe: _recipe,
        pantryStream:
            Stream<List<Map<String, dynamic>>>.value(const []).asBroadcastStream(),
      );

      expect(find.text('na despensa'), findsNothing);
      expect(find.text('Em falta'), findsNothing);
      expect(find.text('Expira amanhã'), findsNothing);
    });

    testWidgets('shows delete control only for custom recipes', (tester) async {
      await _pumpDetails(tester, recipe: _recipe);
      expect(find.byKey(const Key('recipe_details_delete')), findsNothing);

      const custom = Recipe(
        id: 'my_custom_1',
        title: 'Receita personalizada',
        description: 'x',
        difficulty: 'facil',
        estimatedTime: '5 min',
        portions: 2,
        ingredients: [],
        steps: [],
        source: 'custom',
      );
      await _pumpDetails(tester, recipe: custom);
      expect(find.byKey(const Key('recipe_details_delete')), findsOneWidget);
    });

    testWidgets('confirm delete calls onDeleteCustomRecipe and pops route',
        (tester) async {
      String? deletedId;
      const custom = Recipe(
        id: 'del_me',
        title: 'Apagar-me',
        description: 'x',
        difficulty: 'facil',
        estimatedTime: '1 min',
        portions: 1,
        ingredients: [],
        steps: [],
        source: 'custom',
      );

      await _pumpDetails(
        tester,
        recipe: custom,
        onDeleteCustomRecipe: (id) async {
          deletedId = id;
        },
      );

      await tester.tap(find.byKey(const Key('recipe_details_delete')));
      await tester.pumpAndSettle();
      expect(find.text('Apagar receita?'), findsOneWidget);

      final alert = find.byType(AlertDialog);
      await tester.tap(
        find.descendant(
          of: alert,
          matching: find.widgetWithText(TextButton, 'Apagar'),
        ),
      );
      await tester.pumpAndSettle();

      expect(deletedId, 'del_me');
    });

    testWidgets('numbers each step in the procedure list', (tester) async {
      await _pumpDetails(tester, recipe: _recipe);

      expect(find.text('Passo-a-passo'), findsOneWidget);
      expect(find.text('1. Bate os ovos numa taça.'), findsOneWidget);
      expect(
        find.text('2. Aquece a frigideira e cozinha a omelete.'),
        findsOneWidget,
      );
    });

    testWidgets('shows empty placeholders when ingredients/steps are empty',
        (tester) async {
      const empty = Recipe(
        id: 'empty',
        title: 'Sem nada',
        description: '',
        difficulty: 'medio',
        estimatedTime: '',
        portions: 0,
        ingredients: [],
        steps: [],
      );

      await _pumpDetails(tester, recipe: empty);

      expect(find.text('Sem ingredientes definidos.'), findsOneWidget);
      expect(find.text('Sem passos definidos.'), findsOneWidget);
    });

    testWidgets(
        'shows placeholder fastfood icon when recipe has no image',
        (tester) async {
      await _pumpDetails(tester, recipe: _recipe);
      expect(find.byIcon(Icons.fastfood), findsOneWidget);
    });

    testWidgets('shows a friendly error when catalog loader fails',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _wrap(
          RecipeDetailsScreen(
            recipe: _recipe,
            ingredientCatalogLoader: () async =>
                throw Exception('boom'),
            pantryStream: Stream<List<Map<String, dynamic>>>.value(const [])
                .asBroadcastStream(),
            ratingsService: _fakeRatingsService(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Erro ao carregar ingredientes.'), findsOneWidget);
      expect(find.textContaining('boom'), findsOneWidget);
    });
  });
}
