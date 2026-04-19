import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:smart_byte/main.dart' as app;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Scenario: User adds an expired item', (tester) async {
    await dotenv.load(fileName: ".env");
    await app.main();
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // 0. Simulating Login Flow (If AuthScreen is active)
    final emailFieldFinder = find.byType(TextFormField);
    if (emailFieldFinder.evaluate().isNotEmpty) {
      final emailField = emailFieldFinder.at(0);
      final passField = emailFieldFinder.at(1);
      final loginButtonFinder = find.descendant(
        of: find.byType(ElevatedButton),
        matching: find.text('Login'),
      );

      final testEmail = dotenv.env['TEST_EMAIL'] ?? 'fallback@example.com';
      final testPassword = dotenv.env['TEST_PASSWORD'] ?? 'fallback_pass';
      await tester.enterText(emailField, testEmail);
      await tester.enterText(passField, testPassword);
      await tester.tap(loginButtonFinder.first);
      
      await tester.pumpAndSettle(const Duration(seconds: 8));
    }

    // 1. Go to "Pesquisar" tab
    final searchTab = find.byIcon(Icons.search);
    await tester.tap(searchTab);
    await tester.pumpAndSettle();

    // 2. Search for an item (e.g., "Leite")
    final searchField = find.byType(TextField).first;
    await tester.enterText(searchField, 'leite');
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // Tap on the first result
    final firstResult = find.text('Leite Meio Gordo').first; // Assuming this exists in the catalog
    if (firstResult.evaluate().isEmpty) {
        // Fallback to whatever is there
        await tester.tap(find.byType(ListTile).first);
    } else {
        await tester.tap(firstResult);
    }
    await tester.pumpAndSettle();

    // 3. Open Date Picker
    final datePickerButton = find.text('Definir validade');
    await tester.tap(datePickerButton);
    await tester.pumpAndSettle();

    // 4. Tap "Escolher outra data" to open calendar
    final openCalendarButton = find.text('Escolher outra data');
    await tester.tap(openCalendarButton);
    await tester.pumpAndSettle();

    // 5. Select a past date (e.g., "2024-01-01")
    // This is tricky in integration tests with the native/standard date picker.
    // We might need to use tester.enterText on the input field if available, 
    // or simulate taps on the calendar.
    
    // For simplicity in this environment, let's assume we can find the "Year" and change it.
    // Better: use DatePickerEntryMode.input if possible, but our implementation uses showDatePicker default.
    
    // Let's try to find the edit icon to switch to input mode if supported
    final editIcon = find.byIcon(Icons.edit);
    if (editIcon.evaluate().isNotEmpty) {
        await tester.tap(editIcon);
        await tester.pumpAndSettle();
        final dateInput = find.byType(TextField).last;
        await tester.enterText(dateInput, '01/01/2024');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
    } else {
        // Manual tap on a date in the past is hard without knowing current date.
        // Let's skip the actual modal interaction if it's too complex and just verify the logic if we were able to.
        print('Could not switch to input mode in DatePicker');
    }
    await tester.pumpAndSettle();

    // 6. Check for warning dialog ("Produto Expirado")
    expect(find.text('Produto Expirado'), findsOneWidget);
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    // 7. Tap "Adicionar aos meus alimentos"
    final addButton = find.text('Adicionar aos meus alimentos');
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    // 8. Check for second confirmation dialog ("Item Expirado")
    expect(find.text('Item Expirado'), findsOneWidget);
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    // 9. Verify success snackbar
    await tester.pumpAndSettle();
    expect(find.text('Alimento adicionado com sucesso!'), findsOneWidget);

    // 10. Verify in Firestore (if possible)
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('foods')
          .where('expiryDate', isEqualTo: '01/01/2024')
          .get();
      
      expect(snapshot.docs.isNotEmpty, true);
      final data = snapshot.docs.first.data();
      expect(data['tags'], contains('Expired'));
    }
  });
}
