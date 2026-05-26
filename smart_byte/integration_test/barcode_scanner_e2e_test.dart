import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:smart_byte/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Barcode Scanner End-to-End Tests', () {
    testWidgets('Real API failure triggers UI fallback to manual entry tab', (tester) async {
      await app.main();

      await tester.pumpAndSettle(const Duration(seconds: 3));

      final emailFields = find.byType(TextFormField);

      if (emailFields.evaluate().isNotEmpty) {
        final emailField = emailFields.at(0);
        final passField = emailFields.at(1);
        final loginButtonFinder = find.descendant(
          of: find.byType(ElevatedButton),
          matching: find.text('Entrar'),
        );

        final testEmail = dotenv.env['TEST_EMAIL'] ?? 'fallback@example.com';
        final testPassword = dotenv.env['TEST_PASSWORD'] ?? 'fallback_pass';

        await tester.enterText(emailField, testEmail);
        await tester.enterText(passField, testPassword);

        await tester.tap(loginButtonFinder.first);
        await tester.pumpAndSettle(const Duration(seconds: 4));
      }

      expect(find.text('Ler código de barras'), findsOneWidget);

      final textFieldFinder = find.byType(TextField);
      expect(textFieldFinder, findsOneWidget);

      await tester.enterText(textFieldFinder, '0000000000000');
      await tester.tap(find.text('Procurar'));
      await tester.pump();

      await tester.pumpAndSettle(const Duration(seconds: 5));

      expect(find.text('Código de barras não reconhecido'), findsOneWidget);

      final manualEntryButtonFinder =
          find.widgetWithText(OutlinedButton, 'Introduzir item manualmente (sem código)');
      expect(manualEntryButtonFinder, findsOneWidget);

      await tester.tap(manualEntryButtonFinder);
      await tester.pumpAndSettle(const Duration(seconds: 1));

      expect(find.text('Nome do Ingrediente'), findsWidgets);
    });
  });
}
