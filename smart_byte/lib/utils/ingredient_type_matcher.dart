import 'package:openfoodfacts/openfoodfacts.dart';

import '../models/ingredient_type.dart';

/// Picks the best [IngredientType] for an Open Food Facts product using name overlap.
IngredientType? matchIngredientTypeFromProduct(
  Product product,
  List<IngredientType> catalog,
) {
  final name = (product.productName ?? '').toLowerCase();
  final generic = (product.genericName ?? '').toLowerCase();
  final brands = (product.brands ?? '').toLowerCase();
  final categories = (product.categoriesTags ?? const <String>[])
      .join(' ')
      .toLowerCase();
  final text = '$name $generic $brands $categories';

  if (text.trim().isEmpty) return null;

  IngredientType? best;
  var bestScore = 0;

  for (final t in catalog) {
    var score = 0;
    for (final candidate in [t.nameEn, t.namePt]) {
      final n = candidate.toLowerCase().trim();
      if (n.length < 3) continue;
      if (text.contains(n)) score += n.length;
    }
    if (score > bestScore) {
      bestScore = score;
      best = t;
    }
  }

  const minScore = 4;
  if (best != null && bestScore >= minScore) return best;
  return null;
}
