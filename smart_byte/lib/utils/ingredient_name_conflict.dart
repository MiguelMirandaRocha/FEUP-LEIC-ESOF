import '../models/ingredient_type.dart';

String normalizeIngredientDisplayName(String s) => s.trim().toLowerCase();

/// True if [namePt] or [nameEn] collides with any [name_pt] / [name_en] in [catalog]
/// (case-insensitive, trimmed), optionally ignoring one id (e.g. when editing).
bool hasIngredientNameConflict({
  required String namePt,
  required String nameEn,
  required List<IngredientType> catalog,
  String? excludeIngredientId,
}) {
  final nPt = normalizeIngredientDisplayName(namePt);
  final nEn = normalizeIngredientDisplayName(nameEn);
  if (nPt.isEmpty && nEn.isEmpty) return true;

  for (final t in catalog) {
    if (excludeIngredientId != null && t.id == excludeIngredientId) continue;
    final tp = normalizeIngredientDisplayName(t.namePt);
    final te = normalizeIngredientDisplayName(t.nameEn);
    if (nPt.isNotEmpty) {
      if (nPt == tp || nPt == te) return true;
    }
    if (nEn.isNotEmpty) {
      if (nEn == tp || nEn == te) return true;
    }
  }
  return false;
}
