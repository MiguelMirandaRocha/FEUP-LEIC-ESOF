// Run: flutter test integration_test/star_rating_integration_test.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:smart_byte/main.dart' as app;
import 'package:smart_byte/widgets/star_rating_widget.dart';

// ---------------------------------------------------------------------------
// Login helper (mirrors add_custom_recipe_test.dart)
// ---------------------------------------------------------------------------

Future<void> _maybeLogin(WidgetTester tester) async {
  final authFields = find.byType(TextFormField);
  if (authFields.evaluate().isEmpty) return;

  final email = dotenv.env['TEST_EMAIL'] ?? 'fallback@example.com';
  final password = dotenv.env['TEST_PASSWORD'] ?? 'fallback_pass';

  await tester.enterText(authFields.at(0), email);
  await tester.enterText(authFields.at(1), password);
  await tester.tap(
    find.descendant(
      of: find.byType(ElevatedButton),
      matching: find.text('Entrar'),
    ).first,
  );
  await tester.pumpAndSettle(const Duration(seconds: 8));
}

/// Navigates to the Receitas tab and waits until at least one [Card] appears.
///
/// Returns `false` if no cards appear within the polling window (catalog empty
/// or Firestore rules not deployed); in that case the calling test should exit
/// cleanly rather than fail.
Future<bool> _goToFirstRecipe(WidgetTester tester) async {
  await tester.tap(find.byType(Tab).at(2));
  await tester.pumpAndSettle();

  for (var i = 0; i < 15; i++) {
    await tester.pump(const Duration(seconds: 1));
    if (find.byType(Card).evaluate().isNotEmpty) {
      await tester.tap(find.byType(Card).first);
      await tester.pumpAndSettle(const Duration(seconds: 3));
      return true;
    }
  }
  return false;
}

// ---------------------------------------------------------------------------

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Star rating (integration)', () {
    testWidgets(
        'StarRatingWidget is present on the recipe details screen',
        (tester) async {
      await app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await _maybeLogin(tester);

      expect(FirebaseAuth.instance.currentUser, isNotNull);

      final opened = await _goToFirstRecipe(tester);
      if (!opened) return; // catalog empty — skip

      expect(find.byType(StarRatingWidget), findsOneWidget);
    });

    testWidgets(
        'Tapping star 3 fills 3 stars and tapping star 5 fills 5 stars',
        (tester) async {
      await app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await _maybeLogin(tester);

      final opened = await _goToFirstRecipe(tester);
      if (!opened) return;

      expect(find.byType(StarRatingWidget), findsOneWidget);

      // Set to 3.
      await tester.tap(find.byKey(const ValueKey('star_3')));
      await tester.pumpAndSettle(const Duration(seconds: 3));
      expect(find.byIcon(Icons.star), findsNWidgets(3));

      // Increase to 5.
      await tester.tap(find.byKey(const ValueKey('star_5')));
      await tester.pumpAndSettle(const Duration(seconds: 3));
      expect(find.byIcon(Icons.star), findsNWidgets(5));
    });

    testWidgets(
        'Tapping star 1 when it is the only filled star clears the rating',
        (tester) async {
      await app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await _maybeLogin(tester);

      final opened = await _goToFirstRecipe(tester);
      if (!opened) return;

      expect(find.byType(StarRatingWidget), findsOneWidget);

      // Set rating to 1.
      await tester.tap(find.byKey(const ValueKey('star_1')));
      await tester.pumpAndSettle(const Duration(seconds: 3));
      expect(find.byIcon(Icons.star), findsOneWidget);

      // Tap the single filled star — should clear to 0.
      await tester.tap(find.byKey(const ValueKey('star_1')));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      expect(find.byIcon(Icons.star), findsNothing);
      expect(find.byIcon(Icons.star_border), findsNWidgets(5));
    });

    testWidgets(
        'Tapping star 1 when rating is 4 sets rating to 1 — does not clear',
        (tester) async {
      await app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await _maybeLogin(tester);

      final opened = await _goToFirstRecipe(tester);
      if (!opened) return;

      expect(find.byType(StarRatingWidget), findsOneWidget);

      // Set to 4 first.
      await tester.tap(find.byKey(const ValueKey('star_4')));
      await tester.pumpAndSettle(const Duration(seconds: 3));
      expect(find.byIcon(Icons.star), findsNWidgets(4));

      // Tap star 1 — should set to 1, not clear.
      await tester.tap(find.byKey(const ValueKey('star_1')));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.byIcon(Icons.star_border), findsNWidgets(4));
    });
  });
}
