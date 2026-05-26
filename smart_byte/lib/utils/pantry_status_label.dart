/// Whether [daysLeft] falls within the 72-hour urgency window (0–3 days).
bool isExpiringSoon(int? daysLeft) {
  if (daysLeft == null) return false;
  return daysLeft >= 0 && daysLeft <= 3;
}

/// Human-readable pantry status for a recipe ingredient row.
///
/// [inPantry] is false when the ingredient type is absent from [PantryIndex]
/// (including expired stock, which is excluded from the index).
String pantryStatusLabel({required bool inPantry, int? daysLeft}) {
  if (!inPantry) return 'Em falta';
  if (daysLeft == null) return 'Na despensa';
  if (daysLeft == 0) return 'Expira hoje';
  if (daysLeft == 1) return 'Expira amanhã';
  if (daysLeft <= 3) return 'Expira em $daysLeft dias';
  return 'Faltam $daysLeft dias';
}
