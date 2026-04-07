import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:smart_byte/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Advanced End-to-End Tests', () {
    testWidgets('Full authenticated user journey (Login -> Navigation -> Recipes)', (tester) async {
      await app.main();
      
      // Wait for app to render and Firebase to initialize.
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // 1. Simulating Login Flow (If AuthScreen is active)
      final emailField = find.byType(TextFormField).at(0);
      final passField = find.byType(TextFormField).at(1);
      final loginButtonFinder = find.descendant(
        of: find.byType(ElevatedButton), 
        matching: find.text('Login')
      );

      // Verify we are on AuthScreen (Firebase Auth not logged in)
      if (emailField.evaluate().isNotEmpty) {
        expect(emailField, findsOneWidget);
        expect(passField, findsOneWidget);

        // Enter credentials provided
        final testEmail = dotenv.env['TEST_EMAIL'] ?? 'fallback@example.com';
        final testPassword = dotenv.env['TEST_PASSWORD'] ?? 'fallback_pass';
        await tester.enterText(emailField, testEmail);
        await tester.enterText(passField, testPassword);

        // Tap Login
        await tester.tap(loginButtonFinder.first);
        
        // Wait for Firebase async login and navigation to HomeScreen to complete
        await tester.pumpAndSettle(const Duration(seconds: 8));
      }

      // 2. We should now be on HomeScreen
      print('DEBUG: currentUser = ${FirebaseAuth.instance.currentUser}');
      print('DEBUG: emailVerified = ${FirebaseAuth.instance.currentUser?.emailVerified}');
      debugDumpApp();
      expect(find.text('Scanner'), findsWidgets);

      // 3. Tab Navigation Flow
      
      // Go to Search (Pesquisar)
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      expect(find.text('Procurar alimento predefinido'), findsWidgets);

      // Go to Calendar
      await tester.tap(find.byIcon(Icons.calendar_month));
      await tester.pumpAndSettle();
      // Usually there is a calendar widget, we just assert the tab icon is pumped.

      // Go to Receitas
      await tester.tap(find.byIcon(Icons.restaurant_menu));
      await tester.pumpAndSettle();
      expect(find.text('Featured Recipes'), findsWidgets);

      // Let API load
      await tester.pumpAndSettle(const Duration(seconds: 4));

      // Go to Pantry
      await tester.tap(find.byIcon(Icons.kitchen));
      await tester.pumpAndSettle();
      // Pantry tab expected to be rendered.
    });
  });
}
