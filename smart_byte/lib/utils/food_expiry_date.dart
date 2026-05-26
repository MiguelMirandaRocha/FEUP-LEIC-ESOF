/// Parses pantry expiry strings stored in Firestore (`expiryDate`):
/// `dd/MM/yyyy` (primary) or ISO/other strings understood by [DateTime.tryParse].
DateTime? parseFoodExpiryDate(String? raw) {
  if (raw == null) return null;
  final s = raw.trim();
  if (s.isEmpty) return null;

  final parts = s.split('/');
  if (parts.length == 3) {
    final d = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final y = int.tryParse(parts[2]);
    if (d != null && m != null && y != null) {
      return DateTime(y, m, d);
    }
  }

  return DateTime.tryParse(s);
}

/// Relative validity line used in pantry UI (matches [PantryTab] bottom sheet copy).
String describePantryExpiryDaysLeftPt(int daysLeft) {
  if (daysLeft < 0) return 'Expirado há ${-daysLeft} dia(s)';
  if (daysLeft == 0) return 'Expira hoje';
  return 'Faltam $daysLeft dia(s)';
}
