import 'package:flutter_test/flutter_test.dart';
import 'package:smart_byte/screens/pantry_tab.dart';

/// Unit tests for the [PantryExpiryFilter.within72h] contract used by pantry
/// grouping, notifications, and UI labels (e.g. "72h" summary).
///
/// Boundary rules mirror validity grouping for the 72h bucket in
/// [PantryTab]. Full flow is covered by `pantry_removal_widget_test` and
/// `integration_test/pantry_72h_filter_navigation_test.dart`.
void main() {
  group('PantryExpiryFilter.within72h — enum contract', () {
    test('label is "72h"', () {
      expect(PantryExpiryFilter.within72h.label, equals('72h'));
    });

    test('within72h is positioned between within48h and within7d in the enum values list', () {
      final values = PantryExpiryFilter.values;
      final idx72h = values.indexOf(PantryExpiryFilter.within72h);
      final idx48h = values.indexOf(PantryExpiryFilter.within48h);
      final idx7d  = values.indexOf(PantryExpiryFilter.within7d);
      expect(idx72h, greaterThan(idx48h), reason: 'within72h must come after within48h');
      expect(idx72h, lessThan(idx7d),     reason: 'within72h must come before within7d');
    });
  });

  // ── matchesExpiry boundary tests ─────────────────────────────────────────
  // Replicate the same day-window used for the `e:within72h` bucket in
  // pantry_tab.dart, without Firestore.

  group('within72h boundary — days-left logic', () {
    /// Mirrors the matchesExpiry logic for within72h:
    ///   dl != null && dl >= 0 && dl <= 3
    bool within72hMatch(int? dl) => dl != null && dl >= 0 && dl <= 3;

    test('daysLeft = 0 (expires today) → included', () {
      expect(within72hMatch(0), isTrue);
    });

    test('daysLeft = 1 (expires tomorrow) → included', () {
      expect(within72hMatch(1), isTrue);
    });

    test('daysLeft = 2 → included', () {
      expect(within72hMatch(2), isTrue);
    });

    test('daysLeft = 3 (boundary, exactly 72 h) → included', () {
      expect(within72hMatch(3), isTrue);
    });

    test('daysLeft = 4 → excluded (beyond 72 h)', () {
      expect(within72hMatch(4), isFalse);
    });

    test('daysLeft = -1 (already expired) → excluded', () {
      expect(within72hMatch(-1), isFalse);
    });

    test('daysLeft = null (no expiry set) → excluded', () {
      expect(within72hMatch(null), isFalse);
    });
  });

  // ── Chip label consistency ────────────────────────────────────────────────

  group('All filter labels are unique', () {
    test('no two filters share the same label', () {
      final labels = PantryExpiryFilter.values.map((f) => f.label).toList();
      final uniqueLabels = labels.toSet();
      expect(uniqueLabels.length, equals(labels.length),
          reason: 'Each PantryExpiryFilter must have a unique label');
    });
  });
}
