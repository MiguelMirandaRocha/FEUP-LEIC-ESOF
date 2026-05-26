import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:integration_test/integration_test.dart';

import 'package:smart_byte/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Custom ingredient (integration)', () {
    testWidgets('User can create a custom ingredient', (tester) async {
      await app.main();

      // Wait for app to render and Firebase to initialize.
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // If we're on AuthScreen, attempt login (same overall pattern as app_test.dart,
      // but safe when fields are not present).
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

      expect(find.text('Scanner'), findsWidgets);

      // Abre entrada manual (OutlinedButton no ecrã do scanner).
      final enterManuallyButton =
          find.widgetWithText(OutlinedButton, 'Introduzir item manualmente (sem código)');
      expect(enterManuallyButton, findsOneWidget);
      await tester.tap(enterManuallyButton);
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Open custom ingredient dialog.
      final openDialogButton =
          find.widgetWithText(OutlinedButton, 'Criar ingrediente personalizado');
      expect(openDialogButton, findsOneWidget);
      await tester.tap(openDialogButton);
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Wait for dialog to appear (pickers may still be loading initially).
      expect(find.text('Novo ingrediente personalizado'), findsOneWidget);

      // Fill in required fields.
      final suffix = DateTime.now().millisecondsSinceEpoch;
      final namePt = 'Ingrediente Teste $suffix';
      final nameEn = 'Test Ingredient $suffix';

      final namePtField =
          find.widgetWithText(TextFormField, 'Nome (PT)');
      final nameEnField =
          find.widgetWithText(TextFormField, 'Nome (EN)');
      expect(namePtField, findsOneWidget);
      expect(nameEnField, findsOneWidget);

      await tester.enterText(namePtField, namePt);
      await tester.enterText(nameEnField, nameEn);
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // If pickers are still loading, wait a bit more (up to ~15s) for "Guardar" to enable.
      final saveButton = find.widgetWithText(FilledButton, 'Guardar');
      for (var i = 0; i < 15; i++) {
        if (saveButton.evaluate().isNotEmpty) {
          final btn = tester.widget<FilledButton>(saveButton);
          if (btn.onPressed != null) break;
        }
        await tester.pump(const Duration(seconds: 1));
      }

      // Guardar
      expect(saveButton, findsOneWidget);
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle(const Duration(seconds: 12));

      // Success snackbar + dialog should close.
      expect(find.text('Ingrediente personalizado criado.'), findsOneWidget);
      expect(find.text('Novo ingrediente personalizado'), findsNothing);
    });
  });
}

