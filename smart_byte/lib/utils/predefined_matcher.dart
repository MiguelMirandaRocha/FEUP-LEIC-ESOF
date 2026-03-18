import 'package:openfoodfacts/openfoodfacts.dart';

import '../catalog/predefined_foods.dart';
import '../models/predefined_food.dart';
import 'generic_name.dart';

PredefinedFood matchPredefinedFoodFromProduct(Product product) {
  final genericName = getGenericNameFromProduct(product).toLowerCase();
  for (final item in kPredefinedFoods) {
    if (item.name.toLowerCase() == genericName) return item;
  }

  // keyword fallback (just in case generic_name mapping is too generic)
  final text =
      '${product.productName ?? ''} ${product.genericName ?? ''} ${(product.categoriesTags ?? []).join(' ')}'
          .toLowerCase();

  if (text.contains('leite') || text.contains('milk') || text.contains('dairy')) {
    return kPredefinedFoods.firstWhere((e) => e.key == 'milk');
  }
  if (text.contains('iogurte') || text.contains('yogurt')) {
    return kPredefinedFoods.firstWhere((e) => e.key == 'yogurt');
  }
  if (text.contains('queijo') || text.contains('cheese')) {
    return kPredefinedFoods.firstWhere((e) => e.key == 'cheese');
  }
  if (text.contains('carne') || text.contains('meat')) {
    return kPredefinedFoods.firstWhere((e) => e.key == 'meat');
  }
  if (text.contains('peixe') || text.contains('fish')) {
    return kPredefinedFoods.firstWhere((e) => e.key == 'fish');
  }
  if (text.contains('massa') || text.contains('pasta')) {
    return kPredefinedFoods.firstWhere((e) => e.key == 'pasta');
  }
  if (text.contains('arroz') || text.contains('rice')) {
    return kPredefinedFoods.firstWhere((e) => e.key == 'rice');
  }

  // Default.
  return kPredefinedFoods.firstWhere((e) => e.key == 'snack');
}

