import 'package:openfoodfacts/openfoodfacts.dart';

import '../models/predefined_food.dart';

/// Suggests a typical expiry duration (in days) based on product name and categories.
/// The barcode only identifies the product type; actual expiry depends on the batch, so this is a rough guide.
int? suggestExpiryDays(Product? product) {
  if (product == null) return null;

  final name = (product.productName ?? '').toLowerCase();
  final generic = (product.genericName ?? '').toLowerCase();
  final categories = product.categoriesTags ?? <String>[];
  final categoriesStr = categories.join(' ').toLowerCase();

  final text = '$name $generic $categoriesStr';

  // Muito perecível: 3–7 dias
  if (_matches(text, ['leite', 'dairy', 'lait', 'milk', 'iogurte', 'yogurt', 'queijo fresco', 'fresh cheese', 'creme', 'cream'])) return 7;
  if (_matches(text, ['carne', 'meat', 'viande', 'peixe', 'fish', 'pescado', 'frango', 'chicken', 'hambúrguer'])) return 5;
  if (_matches(text, ['salada', 'salad', 'folhas', 'leaf', 'pré-preparado', 'prepared'])) return 5;
  if (_matches(text, ['pão', 'bread', 'pain', 'bolo', 'cake', 'tarte', 'tart'])) return 5;

  // Perecível: 1–3 semanas
  if (_matches(text, ['queijo', 'cheese', 'fromage'])) return 21;
  if (_matches(text, ['ovo', 'egg', 'oeuf'])) return 21;
  if (_matches(text, ['fiambre', 'ham', 'charcuterie', 'enchidos'])) return 14;

  // Semiperecível: 1–2 meses
  if (_matches(text, ['sumo', 'juice', 'jus', 'néctar', 'nectar'])) return 45;
  if (_matches(text, ['manteiga', 'butter', 'beurre'])) return 60;

  // Estável: vários meses a 1 ano
  if (_matches(text, ['conserva', 'enlatado', 'canned', 'conserve', 'lata'])) return 365;
  if (_matches(text, ['arroz', 'rice', 'riz', 'massa', 'pasta', 'macarrão', 'spaghetti'])) return 365;
  if (_matches(text, ['cereal', 'flocos', 'flakes', 'granola'])) return 180;
  if (_matches(text, ['óleo', 'oil', 'huile', 'azeite'])) return 365;
  if (_matches(text, ['mel', 'honey', 'miel', 'açúcar', 'sugar', 'sucre'])) return 365;
  if (_matches(text, ['chocolate', 'cacau', 'cocoa'])) return 365;
  if (_matches(text, ['bolacha', 'biscuit', 'cookie', 'biscoito'])) return 180;
  if (_matches(text, ['frutos secos', 'nuts', 'noix', 'amendoim'])) return 180;
  if (_matches(text, ['café', 'coffee', 'chá', 'tea', 'thé'])) return 365;

  // Default: 1 semana se não reconhecermos (seguro)
  return 7;
}

bool _matches(String text, List<String> keywords) {
  return keywords.any((k) => text.contains(k));
}

/// Suggests a typical expiry duration (in days) for a predefined catalog food.
/// This is used in manual add flow.
int? suggestExpiryDaysForPredefined(PredefinedFood? food) {
  if (food == null) return null;

  switch (food.key) {
    case 'milk':
    case 'yogurt':
    case 'bread':
      return 7;
    case 'meat':
    case 'fish':
      return 5;
    case 'eggs':
    case 'cheese':
      return 21;
    case 'butter':
      return 60;
    case 'juice':
      return 45;
    case 'cereal':
    case 'cookies':
      return 180;
    case 'pasta':
    case 'rice':
    case 'canned':
    case 'coffee':
    case 'tea':
    case 'oil':
    case 'chocolate':
      return 365;
  }

  // Tag-based fallback.
  if (food.tags.contains('dairy')) return 14;
  if (food.tags.contains('meat') || food.tags.contains('fish')) return 5;
  if (food.tags.contains('grain') || food.tags.contains('pantry')) return 180;
  if (food.tags.contains('drink')) return 30;

  return 7;
}
