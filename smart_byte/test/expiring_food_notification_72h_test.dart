import 'package:flutter_test/flutter_test.dart';
import 'package:smart_byte/utils/expiring_food_notification_service.dart';

/// Unit tests for the 72-hour notification filtering logic.
///
/// These tests do NOT require Firebase — they exercise only the pure helper
/// functions [filterItemsWithin72h] and [parseExpiryDate] that were extracted
/// from [notifyExpiringFoods] specifically to make this testing possible.
///
/// Tests that would duplicate the work already done in the existing
/// notification integration test (background task scheduling, permission
/// flow, Workmanager registration) are intentionally omitted here.
void main() {
  // ── filterItemsWithin72h ──────────────────────────────────────────────────

  group('filterItemsWithin72h', () {
    FoodGroup group(String name, int daysLeft) =>
        FoodGroup(name: name, daysLeft: daysLeft, count: 1);

    test('includes item expiring today (daysLeft = 0)', () {
      final result = filterItemsWithin72h([group('Milk', 0)]);
      expect(result, hasLength(1));
      expect(result.first.name, 'Milk');
    });

    test('includes item expiring in 1 day', () {
      final result = filterItemsWithin72h([group('Eggs', 1)]);
      expect(result, hasLength(1));
    });

    test('includes item expiring in 2 days', () {
      final result = filterItemsWithin72h([group('Bread', 2)]);
      expect(result, hasLength(1));
    });

    test('includes item expiring in exactly 3 days (boundary — within 72 h)', () {
      final result = filterItemsWithin72h([group('Cheese', 3)]);
      expect(result, hasLength(1));
    });

    test('excludes item expiring in 4 days (beyond 72 h)', () {
      final result = filterItemsWithin72h([group('Butter', 4)]);
      expect(result, isEmpty);
    });

    test('excludes already-expired item (daysLeft = -1)', () {
      final result = filterItemsWithin72h([group('Old Yogurt', -1)]);
      expect(result, isEmpty);
    });

    test('excludes item with large negative daysLeft', () {
      final result = filterItemsWithin72h([group('Ancient Relic', -30)]);
      expect(result, isEmpty);
    });

    test('returns empty list when input is empty', () {
      final result = filterItemsWithin72h([]);
      expect(result, isEmpty);
    });

    test('filters mixed list correctly', () {
      final groups = [
        group('A', -1), // expired  → excluded
        group('B',  0), // today    → included
        group('C',  2), // 2 days   → included
        group('D',  3), // 3 days   → included (boundary)
        group('E',  4), // 4 days   → excluded
        group('F', 10), // 10 days  → excluded
      ];
      final result = filterItemsWithin72h(groups);
      expect(result.map((g) => g.name).toList(), containsAll(['B', 'C', 'D']));
      expect(result.map((g) => g.name).toList(), isNot(contains('A')));
      expect(result.map((g) => g.name).toList(), isNot(contains('E')));
      expect(result.map((g) => g.name).toList(), isNot(contains('F')));
      expect(result, hasLength(3));
    });

    test('preserves count field of items', () {
      final g = FoodGroup(name: 'Tomato', daysLeft: 1, count: 5);
      final result = filterItemsWithin72h([g]);
      expect(result.first.count, equals(5));
    });
  });

  // ── payload constant ──────────────────────────────────────────────────────

  group('kExpiringFood72hPayload', () {
    test('payload constant is "expiring_food_72h"', () {
      expect(kExpiringFood72hPayload, equals('expiring_food_72h'));
    });
  });

  // ── parseExpiryDate ───────────────────────────────────────────────────────

  group('parseExpiryDate', () {
    test('parses ISO format yyyy-MM-dd', () {
      final result = parseExpiryDate('2026-06-01');
      expect(result, equals(DateTime(2026, 6, 1)));
    });

    test('parses European dd/MM/yyyy format', () {
      final result = parseExpiryDate('15/08/2026');
      expect(result, equals(DateTime(2026, 8, 15)));
    });

    test('returns null for empty string', () {
      expect(parseExpiryDate(''), isNull);
    });

    test('returns null for invalid string', () {
      expect(parseExpiryDate('not-a-date'), isNull);
    });

    test('trims whitespace before parsing', () {
      final result = parseExpiryDate('  2026-01-10  ');
      expect(result, equals(DateTime(2026, 1, 10)));
    });
  });
}
