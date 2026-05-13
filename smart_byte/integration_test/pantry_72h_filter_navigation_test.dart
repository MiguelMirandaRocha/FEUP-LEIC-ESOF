import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:smart_byte/main.dart' as app;
import 'package:smart_byte/screens/pantry_tab.dart';

/// Integration tests for the notification → Pantry 72h filter navigation
/// contract (Phase 3).
///
/// What is tested:
///   • [PantryTab] opened with [initialExpiryFilter] = [PantryExpiryFilter.within72h]
///     renders with the "72h" chip selected from the start — verifying the
///     UI contract that the notification tap handler relies on.
///
/// What is NOT tested here (already covered elsewhere):
///   • Background task scheduling (existing notification integration tests).
///   • The OS delivering the notification and calling the tap callback —
///     this requires a device-level automation that is outside the scope of
///     Flutter integration tests.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('PantryTab initialExpiryFilter — navigation contract (Phase 3)', () {
    testWidgets(
      'PantryTab opened with within72h shows the 72h chip as selected',
      (tester) async {
        // ── App boot ────────────────────────────────────────────────────────
        await app.main();
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // ── Login if needed ──────────────────────────────────────────────────
        final authFields = find.byType(TextFormField);
        if (authFields.evaluate().isNotEmpty) {
          final testEmail    = dotenv.env['TEST_EMAIL']    ?? 'fallback@example.com';
          final testPassword = dotenv.env['TEST_PASSWORD'] ?? 'fallback_pass';

          await tester.enterText(authFields.at(0), testEmail);
          await tester.enterText(authFields.at(1), testPassword);
          await tester.tap(
            find.descendant(
              of: find.byType(ElevatedButton),
              matching: find.text('Login'),
            ).first,
          );
          await tester.pumpAndSettle(const Duration(seconds: 4));
        }

        debugPrint('DEBUG: currentUser = ${FirebaseAuth.instance.currentUser}');
        expect(find.text('Scanner'), findsWidgets,
            reason: 'Expected to be on HomeScreen after login');

        // ── Navigate to Pantry tab (index 4) ─────────────────────────────────
        await tester.tap(find.byType(Tab).at(4));
        await tester.pumpAndSettle(const Duration(seconds: 1));

        // ── Verify default state: "All" chip is selected ──────────────────────
        // The _ExpiryFilterRow renders one ChoiceChip per filter value.
        // ChoiceChip.selected == true means the chip has a filled background.
        // NOTE: _CategoryFilterRow also has an "All" ChoiceChip, so we must
        // scope the finder to the expiryFilterRow key to avoid ambiguity.
        final expiryRow = find.byKey(const ValueKey('expiryFilterRow'));
        expect(expiryRow, findsOneWidget);

        final allChip = find.descendant(
          of: expiryRow,
          matching: find.widgetWithText(ChoiceChip, 'All'),
        );
        expect(allChip, findsOneWidget,
            reason: '"All" chip should be present in the Expiry filter row');

        final allChipWidget = tester.widget<ChoiceChip>(allChip);
        expect(allChipWidget.selected, isTrue,
            reason: '"All" chip should be selected by default');

        // ── Simulate notification tap: push HomeScreen with within72h filter ──
        // We trigger the same navigation that the notification handler uses.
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

        // ── Navigate to Pantry tab in the newly pushed HomeScreen ─────────────
        await tester.tap(find.byType(Tab).at(4));
        await tester.pumpAndSettle(const Duration(seconds: 1));

        // ── Verify 72h chip is now selected ───────────────────────────────────
        final expiryRow2 = find.byKey(const ValueKey('expiryFilterRow'));
        expect(expiryRow2, findsOneWidget);

        final chip72h = find.descendant(
          of: expiryRow2,
          matching: find.widgetWithText(ChoiceChip, '72h'),
        );
        expect(chip72h, findsOneWidget,
            reason: '"72h" chip should be present in the Expiry filter row');

        final chip72hWidget = tester.widget<ChoiceChip>(chip72h);
        expect(chip72hWidget.selected, isTrue,
            reason:
                '"72h" chip should be selected when PantryTab receives '
                'initialExpiryFilter: within72h from the notification tap handler');
      },
    );
  });
}
