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
      await tester.pumpAndSettle(const Duration(seconds: 2));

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
        await tester.pumpAndSettle(const Duration(seconds: 3));
      }

      // 2. We should now be on HomeScreen
      debugPrint('DEBUG: currentUser = ${FirebaseAuth.instance.currentUser}');
      expect(find.text('Scanner'), findsWidgets);

      // 3. Tab Navigation Flow
      
      // Go to Search (Pesquisar) - Index 1
      await tester.tap(find.byType(Tab).at(1));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.text('Procurar ingrediente (PT ou EN)'), findsWidgets);

      // Go to Calendar - Index 2
      await tester.tap(find.byType(Tab).at(2));
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Go to Receitas - Index 3 (now powered by the Firestore catalog).
      await tester.tap(find.byType(Tab).at(3));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      // New Firestore-backed recipes screen: should show a SearchBar.
      expect(find.byType(SearchBar), findsOneWidget);
      expect(find.text('Search for recipes...'), findsOneWidget);

      // Typing should update the query live (doesn't assume Firestore has data).
      final editable = find.descendant(
        of: find.byType(SearchBar),
        matching: find.byType(EditableText),
      );
      expect(editable, findsOneWidget);
      await tester.enterText(editable, 'atum');
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Go to Pantry - Index 4
      await tester.tap(find.byType(Tab).at(4));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      // Pantry tab expected to be rendered.
    });
  });
}
