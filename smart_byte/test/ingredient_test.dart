import 'package:flutter_test/flutter_test.dart';
import 'package:smart_byte/models/ingredient.dart';

void main() {
  group('Ingredient Unit Tests', () {
    test('expirationProgress returns 1.0 when item is already expired', () {
      final item = Ingredient(
        name: 'Expired Milk',
        addedDate: DateTime.now().subtract(const Duration(days: 10)),
        expirationDate: DateTime.now().subtract(const Duration(days: 2)),
      );

      expect(item.expirationProgress, 1.0);
    });

    test('expirationProgress calculates correct ratio for unexpired item', () {
      final now = DateTime.now();
      final added = now.subtract(const Duration(days: 5));
      final expiration = now.add(const Duration(days: 5));

      final item = Ingredient(
        name: 'Fresh Milk',
        addedDate: added,
        expirationDate: expiration,
      );

      // Total duration = 10 days. Elapsed = 5 days. Progress should be 0.5.
      // Allow slight difference due to execution time.
      expect(item.expirationProgress, closeTo(0.5, 0.01));
    });

    test('expirationProgress returns 0.0 when just added', () {
      final now = DateTime.now();
      final expiration = now.add(const Duration(days: 10));

      final item = Ingredient(
        name: 'Just Added',
        addedDate: now,
        expirationDate: expiration,
      );

      expect(item.expirationProgress, closeTo(0.0, 0.01));
    });

    test('daysLeft calculates correct integer days', () {
      final now = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 12);
      final expiration = now.add(const Duration(days: 10, hours: 5));

      final item = Ingredient(
        name: 'Test Item',
        addedDate: now,
        expirationDate: expiration,
      );

      expect(item.daysLeft, 10);
    });

    test('fromMap correctly parses Firestore-like data', () {
      final data = {
        'name_pt': 'Leite',
        'brand': 'Mimosa',
        'amount': 500.0,
        'units': 'ml',
        'expiryDate': '31/12/2026',
        'addedAt': '2024-01-01T12:00:00Z',
      };

      final item = Ingredient.fromMap(data);

      expect(item.name, 'Leite');
      expect(item.brand, 'Mimosa');
      expect(item.quantity, '500 ml');
      expect(item.expirationDate.year, 2026);
      expect(item.expirationDate.month, 12);
      expect(item.expirationDate.day, 31);
    });
  });
}
