import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:integration_test/integration_test.dart';

import 'package:smart_byte/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Ingredient sorting (integration)', () {
    testWidgets('Search suggestions keep catalog order (porco)', (tester) async {
      await app.main();

      // Wait for app to render and Firebase to initialize.
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // If we're on AuthScreen, attempt login (same pattern as app_test.dart).
      final authFields = find.byType(TextFormField);
      final loginButtonFinder = find.descendant(
        of: find.byType(ElevatedButton),
        matching: find.text('Entrar'),
      );

      if (authFields.evaluate().isNotEmpty) {
        final emailField = authFields.at(0);
        final passField = authFields.at(1);
        final testEmail = dotenv.env['TEST_EMAIL'] ?? 'fallback@example.com';
        final testPassword = dotenv.env['TEST_PASSWORD'] ?? 'fallback_pass';

        await tester.enterText(emailField, testEmail);
        await tester.enterText(passField, testPassword);
        await tester.tap(loginButtonFinder.first);
        await tester.pumpAndSettle(const Duration(seconds: 3));
      }

      // We should now be on HomeScreen with tabs.
      expect(find.text('Scanner'), findsWidgets);

      // Abre o formulário manual (OutlinedButton no ecrã do scanner).
      final enterManuallyButton =
          find.widgetWithText(OutlinedButton, 'Introduzir item manualmente (sem código)');
      expect(enterManuallyButton, findsOneWidget);
      await tester.tap(enterManuallyButton);
      await tester.pumpAndSettle(const Duration(seconds: 1));

      final searchField = find.widgetWithText(TextField, 'Nome do Ingrediente');
      expect(searchField, findsOneWidget);

      // Type a query that matches a known contiguous slice of the bundled CSV.
      await tester.enterText(searchField, 'porco');
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Options are rendered as ListTile with title=Text(opt.namePt).
      final tiles = find.byType(ListTile);
      expect(tiles, findsWidgets);

      String titleText(WidgetTester t, Finder tileFinder) {
        final tile = t.widget<ListTile>(tileFinder);
        final title = tile.title;
        expect(title, isA<Text>());
        return (title as Text).data ?? '';
      }

      // Assert the first suggestions keep the catalog order:
      // 7 Entrecosto (Porco)
      // 8 Lombo de Porco
      // 9 Costeleta de Porco
      final t0 = titleText(tester, tiles.at(0));
      final t1 = titleText(tester, tiles.at(1));
      final t2 = titleText(tester, tiles.at(2));

      expect(t0, 'Entrecosto (Porco)');
      expect(t1, 'Lombo de Porco');
      expect(t2, 'Costeleta de Porco');
    });
  });
}

