import 'expiring_food_notification_service.dart' show parseExpiryDate;

/// A single pantry stock entry keyed by [ingredientTypeId].
class PantryEntry {
  const PantryEntry({
    required this.ingredientTypeId,
    this.daysLeft,
  });

  final String ingredientTypeId;

  /// Calendar days until expiry; `null` when the item has no expiry date.
  final int? daysLeft;
}

/// In-memory index of the user's pantry for recipe matching.
class PantryIndex {
  const PantryIndex(this.byTypeId);

  final Map<String, PantryEntry> byTypeId;

  bool has(String ingredientTypeId) => byTypeId.containsKey(ingredientTypeId);

  PantryEntry? entryFor(String ingredientTypeId) => byTypeId[ingredientTypeId];
}

/// Builds a [PantryIndex] from Firestore food document data maps.
///
/// - Skips docs without [ingredientTypeId].
/// - Excludes expired items ([daysLeft] &lt; 0).
/// - When multiple items share a type, keeps the smallest [daysLeft] (most urgent).
PantryIndex buildPantryIndexFromFoodDocs(
  Iterable<Map<String, dynamic>> docs, {
  DateTime? referenceDate,
}) {
  final today = referenceDate ?? DateTime.now();
  final todayOnly = DateTime(today.year, today.month, today.day);

  final map = <String, PantryEntry>{};

  for (final d in docs) {
    final typeId = (d['ingredientTypeId'] as String?)?.trim() ?? '';
    if (typeId.isEmpty) continue;

    final daysLeft = _daysLeftFromDoc(d, todayOnly);
    if (daysLeft != null && daysLeft < 0) continue;

    final entry = PantryEntry(ingredientTypeId: typeId, daysLeft: daysLeft);
    final existing = map[typeId];
    map[typeId] = existing == null ? entry : _mergeEntry(existing, entry);
  }

  return PantryIndex(map);
}

int? _daysLeftFromDoc(Map<String, dynamic> d, DateTime todayOnly) {
  final rawExpiry = d['expiryDate'] as String?;
  if (rawExpiry == null || rawExpiry.trim().isEmpty) return null;

  final expiry = parseExpiryDate(rawExpiry);
  if (expiry == null) return null;

  final expiryOnly = DateTime(expiry.year, expiry.month, expiry.day);
  return expiryOnly.difference(todayOnly).inDays;
}

PantryEntry _mergeEntry(PantryEntry a, PantryEntry b) {
  return PantryEntry(
    ingredientTypeId: a.ingredientTypeId,
    daysLeft: _minDaysLeft(a.daysLeft, b.daysLeft),
  );
}

int? _minDaysLeft(int? a, int? b) {
  if (a == null) return b;
  if (b == null) return a;
  return a < b ? a : b;
}
