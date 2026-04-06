import 'package:flutter_test/flutter_test.dart';
import 'package:smart_byte/models/pantry_item.dart';

void main() {
  group('PantryItem Unit Tests', () {
    test('expirationProgress returns 1.0 when item is already expired', () {
      final item = PantryItem(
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

      final item = PantryItem(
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

      final item = PantryItem(
        name: 'Just Added',
        addedDate: now,
        expirationDate: expiration,
      );

      expect(item.expirationProgress, closeTo(0.0, 0.01));
    });
  });
}
