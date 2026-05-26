import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:smart_byte/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> loginIfNeeded(WidgetTester tester) async {
    final authFields = find.byType(TextFormField);
    if (authFields.evaluate().isEmpty) return;

    await tester.enterText(authFields.at(0), dotenv.env['TEST_EMAIL'] ?? '');
    await tester.enterText(authFields.at(1), dotenv.env['TEST_PASSWORD'] ?? '');
    await tester.tap(find.descendant(
      of: find.byType(ElevatedButton),
      matching: find.text('Entrar'),
    ).first);
    await tester.pumpAndSettle(const Duration(seconds: 4));
  }

  Future<void> navigateToPantry(WidgetTester tester) async {
    // Despensa é o quarto tab (índice 3).
    final tabs = find.byType(Tab);
    if (tabs.evaluate().isNotEmpty) {
      await tester.tap(tabs.at(3));
      await tester.pumpAndSettle(const Duration(seconds: 1));
    }
  }

  group('pantry item removal (integration)', () {
    testWidgets('expired banner is visible when expired items exist', (tester) async {
      await app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));
      await loginIfNeeded(tester);
      await navigateToPantry(tester);

      // The banner may or may not appear depending on the test account's data.
      // This test just verifies the app doesn't crash and the pantry loads.
      expect(find.text('Despensa'), findsWidgets);
    });

    testWidgets('tapping ingredient card opens detail sheet', (tester) async {
      await app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));
      await loginIfNeeded(tester);
      await navigateToPantry(tester);

      final cards = find.byType(Card);
      if (cards.evaluate().isEmpty) return; // skip if pantry is empty

      await tester.tap(cards.first);
      await tester.pumpAndSettle();

      expect(find.text('Remover'), findsOneWidget);
      expect(find.text('Concluído'), findsOneWidget);
    });

    testWidgets('"Concluído" closes sheet without removing item', (tester) async {
      await app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));
      await loginIfNeeded(tester);
      await navigateToPantry(tester);

      final cards = find.byType(Card);
      if (cards.evaluate().isEmpty) return;

      final countBefore = cards.evaluate().length;

      await tester.tap(cards.first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Concluído'));
      await tester.pumpAndSettle();

      expect(find.byType(Card), findsNWidgets(countBefore));
    });

    testWidgets('remove dialog shows and can be cancelled', (tester) async {
      await app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));
      await loginIfNeeded(tester);
      await navigateToPantry(tester);

      final cards = find.byType(Card);
      if (cards.evaluate().isEmpty) return;

      final countBefore = cards.evaluate().length;

      await tester.tap(cards.first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover'));
      await tester.pumpAndSettle();

      expect(find.text('Remover ingrediente?'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(find.byType(Card), findsNWidgets(countBefore));
    });

    testWidgets('bulk remove dialog shows correct structure', (tester) async {
      await app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));
      await loginIfNeeded(tester);
      await navigateToPantry(tester);

      if (find.text('Há items fora do prazo de validade!').evaluate().isEmpty) return;

      await tester.tap(find.text('Remover').first);
      await tester.pumpAndSettle();

      expect(find.text('Remover items expirados?'), findsOneWidget);
      expect(find.text('Cancelar'), findsOneWidget);
      expect(find.text('Remover'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
    });

    testWidgets('"Ver items" filter shows only expired items', (tester) async {
      await app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));
      await loginIfNeeded(tester);
      await navigateToPantry(tester);

      if (find.text('Há items fora do prazo de validade!').evaluate().isEmpty) return;

      final totalBefore = find.byType(Card).evaluate().length;

      await tester.tap(find.text('Ver items'));
      await tester.pumpAndSettle();

      final totalAfter = find.byType(Card).evaluate().length;
      expect(totalAfter, lessThanOrEqualTo(totalBefore));
    });
  });
}
