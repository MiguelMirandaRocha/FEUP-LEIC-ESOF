import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_byte/models/ingredient.dart';
import 'package:smart_byte/pantry_screen.dart';
import 'package:smart_byte/widgets/ingredient_card.dart';

void main() {
  final testItems = [
    Ingredient(
      name: 'Apple',
      addedDate: DateTime.now().subtract(const Duration(days: 2)),
      expirationDate: DateTime.now().add(const Duration(days: 5)),
    ),
    Ingredient(
      name: 'Banana',
      addedDate: DateTime.now().subtract(const Duration(days: 5)),
      expirationDate: DateTime.now().add(const Duration(days: 2)),
    ),
    Ingredient(
      name: 'Carrot',
      addedDate: DateTime.now().subtract(const Duration(days: 1)),
      expirationDate: DateTime.now().add(const Duration(days: 10)),
    ),
  ];

  setUp(() {
    // Ensuring a large enough viewport for GridView tests
    final TestWidgetsFlutterBinding binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.implicitView!.physicalSize = const Size(800, 1200);
    binding.platformDispatcher.implicitView!.devicePixelRatio = 1.0;
  });

  group('PantryScreen Widget Tests', () {
    testWidgets('displays pantry items', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        home: PantryScreen(items: testItems),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Apple'), findsOneWidget);
      expect(find.text('Banana'), findsOneWidget);
      expect(find.text('Carrot'), findsOneWidget);
    });

    testWidgets('filters items by search query', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        home: PantryScreen(items: testItems),
      ));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.descendant(
          of: find.byType(SearchBar),
          matching: find.byType(TextField),
        ),
        'app',
      );
      await tester.pumpAndSettle();

      expect(find.text('Apple'), findsOneWidget);
      expect(find.text('Banana'), findsNothing);
      expect(find.text('Carrot'), findsNothing);
    });

    testWidgets('toggles sort order', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        home: PantryScreen(items: testItems),
      ));
      await tester.pumpAndSettle();

      // Default sort is by expiration date: Banana (2 days), Apple (5 days), Carrot (10 days)
      var cards = find.byType(IngredientCard);
      expect(cards, findsNWidgets(3));

      expect((tester.widget(cards.at(0)) as IngredientCard).ingredient.name, 'Banana');
      expect((tester.widget(cards.at(1)) as IngredientCard).ingredient.name, 'Apple');
      expect((tester.widget(cards.at(2)) as IngredientCard).ingredient.name, 'Carrot');

      await tester.tap(find.byKey(const Key('pantryScreenSortButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pantryScreenSort_alphabetical')));
      await tester.pumpAndSettle();

      // Now sorted alphabetically: Apple, Banana, Carrot
      cards = find.byType(IngredientCard);
      expect(cards, findsNWidgets(3));
      expect((tester.widget(cards.at(0)) as IngredientCard).ingredient.name, 'Apple');
      expect((tester.widget(cards.at(1)) as IngredientCard).ingredient.name, 'Banana');
      expect((tester.widget(cards.at(2)) as IngredientCard).ingredient.name, 'Carrot');
    });
  });

  group('IngredientCard Tests', () {
    testWidgets('displays correct expiration date', (WidgetTester tester) async {
      final expiry = DateTime.now().add(const Duration(days: 3));
      final item = Ingredient(
        name: 'Milk',
        addedDate: DateTime.now().subtract(const Duration(days: 1)),
        expirationDate: expiry,
      );

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: IngredientCard(
            ingredient: item,
          ),
        ),
      ));

      final dateStr = '${expiry.day.toString().padLeft(2, '0')}/${expiry.month.toString().padLeft(2, '0')}/${expiry.year}';
      expect(find.text('Validade: $dateStr'), findsOneWidget);
    });

    testWidgets('displays "Expirado" for past dates', (WidgetTester tester) async {
      final item = Ingredient(
        name: 'Old Bread',
        addedDate: DateTime.now().subtract(const Duration(days: 10)),
        expirationDate: DateTime.now().subtract(const Duration(days: 1)),
      );

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: IngredientCard(
            ingredient: item,
          ),
        ),
      ));

      expect(find.text('Expirado'), findsOneWidget);
    });
  });
}
