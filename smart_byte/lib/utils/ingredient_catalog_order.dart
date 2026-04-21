import '../models/ingredient_type.dart';

/// Global CSV/Firestore ids are numeric strings; custom types use Firestore doc ids.
int compareIngredientTypesCatalogOrder(IngredientType a, IngredientType b) {
  final an = int.tryParse(a.id);
  final bn = int.tryParse(b.id);
  if (an != null && bn != null) return an.compareTo(bn);
  if (an != null && bn == null) return -1;
  if (an == null && bn != null) return 1;
  return a.namePt.toLowerCase().compareTo(b.namePt.toLowerCase());
}
