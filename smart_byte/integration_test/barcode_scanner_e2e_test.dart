import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:smart_byte/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Barcode Scanner End-to-End Tests', () {
    testWidgets('Real API failure triggers UI fallback to manual entry tab', (tester) async {
      // 1. Initialize App
      await app.main();
      
      // Wait for app to render, Firebase to initialize, and auto-login to finish if credentials exist.
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // 1b. Simulate Login Flow if needed
      final emailFields = find.byType(TextFormField);
      
      // If we are on AuthScreen, login
      if (emailFields.evaluate().isNotEmpty) {
        final emailField = emailFields.at(0);
        final passField = emailFields.at(1);
        final loginButtonFinder = find.descendant(
          of: find.byType(ElevatedButton), 
          matching: find.text('Login')
        );

        final testEmail = dotenv.env['TEST_EMAIL'] ?? 'fallback@example.com';
        final testPassword = dotenv.env['TEST_PASSWORD'] ?? 'fallback_pass';
        
        await tester.enterText(emailField, testEmail);
        await tester.enterText(passField, testPassword);
        
        await tester.tap(loginButtonFinder.first);
        await tester.pumpAndSettle(const Duration(seconds: 4));
      }

      // 2. We should now be on HomeScreen which defaults to Scanner tab (Index 0)
      expect(find.text('Open Scanner'), findsOneWidget);

      // 3. Find the manual barcode text field
      final textFieldFinder = find.byType(TextField);
      expect(textFieldFinder, findsOneWidget);

      // Enter a guaranteed invalid barcode (13 zeros)
      await tester.enterText(textFieldFinder, '0000000000000');
      
      // Tap Search
      await tester.tap(find.text('Search'));
      
      // Pump to trigger state change to loading
      await tester.pump();
      
      // Wait for the real API request to finish. Since it's a real network request,
      // it might take a bit.
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // 4. Verify API response triggered the Unrecognized Barcode error
      expect(find.text('Unrecognized Barcode'), findsOneWidget);
      
      final manualEntryButtonFinder = find.text('Enter item Manually');
      expect(manualEntryButtonFinder, findsOneWidget);

      // 5. Tap the fallback button
      await tester.tap(manualEntryButtonFinder);
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // 6. Verify we were navigated to the "Pesquisar" tab (Index 1)
      // The search tab should have the specific manual search prompt
      expect(find.text('Procurar ingrediente (PT ou EN)'), findsWidgets);
    });
  });
}
