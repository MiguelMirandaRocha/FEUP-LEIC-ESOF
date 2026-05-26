import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:smart_byte/main.dart' as app;
import 'package:smart_byte/screens/pantry_tab.dart';

/// Integration tests for the notification → Pantry 72h grouping navigation
/// contract (Phase 3).
///
/// What is tested:
///   • [PantryTab] opened with [initialExpiryFilter] = [PantryExpiryFilter.within72h]
///     drills into the 72h validity bucket and shows the summary label ("72h") —
///     verifying the UI contract that the notification tap handler relies on.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('PantryTab initialExpiryFilter — navigation contract (Phase 3)', () {
    testWidgets(
      'PantryTab opened with within72h shows the 72h summary',
      (tester) async {
        await app.main();
        await tester.pumpAndSettle(const Duration(seconds: 2));

        final authFields = find.byType(TextFormField);
        if (authFields.evaluate().isNotEmpty) {
          final testEmail = dotenv.env['TEST_EMAIL'] ?? 'fallback@example.com';
          final testPassword = dotenv.env['TEST_PASSWORD'] ?? 'fallback_pass';

          await tester.enterText(authFields.at(0), testEmail);
          await tester.enterText(authFields.at(1), testPassword);
          await tester.tap(
            find.descendant(
              of: find.byType(ElevatedButton),
              matching: find.text('Entrar'),
            ).first,
          );
          await tester.pumpAndSettle(const Duration(seconds: 4));
        }

        expect(find.text('Scanner'), findsWidgets,
            reason: 'Expected to be on HomeScreen after login');

        await tester.tap(find.byType(Tab).at(3));
        await tester.pumpAndSettle(const Duration(seconds: 1));

        expect(
          find.byKey(const Key('pantryExpiryFilterSummary')),
          findsNothing,
          reason: 'Default pantry should not show an expiry summary label',
        );

        final navState = app.navigatorKey.currentState!;
        navState.pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => const app.HomeScreen(
              initialPantryFilter: PantryExpiryFilter.within72h,
            ),
          ),
          (route) => false,
        );
        await tester.pumpAndSettle(const Duration(seconds: 2));

        await tester.tap(find.byType(Tab).at(3));
        await tester.pumpAndSettle(const Duration(seconds: 1));

        final summary = find.byKey(const Key('pantryExpiryFilterSummary'));
        expect(summary, findsOneWidget,
            reason: 'Summary should appear when opened from notification (72h bucket)');

        final summaryText = tester.widget<Text>(summary);
        expect(summaryText.data, '72h',
            reason:
                'PantryTab with initialExpiryFilter: within72h should surface the "72h" label');
      },
    );
  });
}
