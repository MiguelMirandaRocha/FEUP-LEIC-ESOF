import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_byte/models/pantry_item.dart';
import 'package:smart_byte/pantry_screen.dart';

void main() {
  final testItems = [
    PantryItem(
      name: 'Apple',
      addedDate: DateTime.now().subtract(const Duration(days: 2)),
      expirationDate: DateTime.now().add(const Duration(days: 5)),
    ),
    PantryItem(
      name: 'Banana',
      addedDate: DateTime.now().subtract(const Duration(days: 5)),
      expirationDate: DateTime.now().add(const Duration(days: 2)),
    ),
    PantryItem(
      name: 'Carrot',
      addedDate: DateTime.now().subtract(const Duration(days: 1)),
      expirationDate: DateTime.now().add(const Duration(days: 10)),
    ),
  ];

  group('PantryScreen Widget Tests', () {
    testWidgets('displays pantry items', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        home: PantryScreen(items: testItems),
      ));

      expect(find.text('Apple'), findsOneWidget);
      expect(find.text('Banana'), findsOneWidget);
      expect(find.text('Carrot'), findsOneWidget);
    });

    testWidgets('filters items by search query', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        home: PantryScreen(items: testItems),
      ));

      await tester.enterText(find.byType(TextField), 'app');
      await tester.pump();

      expect(find.text('Apple'), findsOneWidget);
      expect(find.text('Banana'), findsNothing);
      expect(find.text('Carrot'), findsNothing);
    });

    testWidgets('toggles sort order', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        home: PantryScreen(items: testItems),
      ));

      // Default sort is by expiration date: Banana (2 days), Apple (5 days), Carrot (10 days)
      var cards = find.byType(PantryItemCard);
      expect((tester.widget(cards.at(0)) as PantryItemCard).item.name, 'Banana');
      expect((tester.widget(cards.at(1)) as PantryItemCard).item.name, 'Apple');
      expect((tester.widget(cards.at(2)) as PantryItemCard).item.name, 'Carrot');

      // Tap sort button (Icons.calendar_today by default)
      await tester.tap(find.byIcon(Icons.calendar_today));
      await tester.pump();

      // Now sorted alphabetically: Apple, Banana, Carrot
      cards = find.byType(PantryItemCard);
      expect((tester.widget(cards.at(0)) as PantryItemCard).item.name, 'Apple');
      expect((tester.widget(cards.at(1)) as PantryItemCard).item.name, 'Banana');
      expect((tester.widget(cards.at(2)) as PantryItemCard).item.name, 'Carrot');
      
      // Verification of icon change
      expect(find.byIcon(Icons.sort_by_alpha), findsOneWidget);
    });
  });

  group('PantryItemCard Tests', () {
    testWidgets('displays correct expiration text', (WidgetTester tester) async {
      final item = PantryItem(
        name: 'Milk',
        addedDate: DateTime.now().subtract(const Duration(days: 1)),
        expirationDate: DateTime.now().add(const Duration(days: 3, hours: 2)),
      );

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: PantryItemCard(
            item: item,
            progress: 0.25,
            color: Colors.green,
          ),
        ),
      ));

      expect(find.text('3 days left'), findsOneWidget);
    });

    testWidgets('displays "Expired" for past dates', (WidgetTester tester) async {
      final item = PantryItem(
        name: 'Old Bread',
        addedDate: DateTime.now().subtract(const Duration(days: 10)),
        expirationDate: DateTime.now().subtract(const Duration(days: 1)),
      );

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: PantryItemCard(
            item: item,
            progress: 1.0,
            color: Colors.red,
          ),
        ),
      ));

      expect(find.text('Expired'), findsOneWidget);
    });
  });
}
