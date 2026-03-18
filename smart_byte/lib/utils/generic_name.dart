import 'package:openfoodfacts/openfoodfacts.dart';

/// Maps category tag suffixes (without language prefix) to a short Portuguese generic name.
/// Used so all "leites" become "Leite", all "massas" become "Massa", etc.
const Map<String, String> _categoryToGenericName = {
  'leites': 'Leite',
  'milks': 'Leite',
  'lait': 'Leite',
  'iogurtes': 'Iogurte',
  'yogurts': 'Iogurte',
  'queijos': 'Queijo',
  'cheeses': 'Queijo',
  'massas': 'Massa',
  'pastas': 'Massa',
  'arroz': 'Arroz',
  'rices': 'Arroz',
  'cereais': 'Cereais',
  'cereals': 'Cereais',
  'flocos': 'Cereais',
  'pães': 'Pão',
  'breads': 'Pão',
  'bolachas': 'Bolacha',
  'biscuits': 'Bolacha',
  'cookies': 'Bolacha',
  'chocolates': 'Chocolate',
  'carnes': 'Carne',
  'meats': 'Carne',
  'peixes': 'Peixe',
  'fish': 'Peixe',
  'pescado': 'Peixe',
  'ovos': 'Ovo',
  'eggs': 'Ovo',
  'sumos': 'Sumo',
  'juices': 'Sumo',
  'refrigerantes': 'Refrigerante',
  'soft drinks': 'Refrigerante',
  'águas': 'Água',
  'waters': 'Água',
  'óleos': 'Óleo',
  'oils': 'Óleo',
  'azeites': 'Azeite',
  'conservas': 'Conserva',
  'canned': 'Conserva',
  'enlatados': 'Conserva',
  'manteigas': 'Manteiga',
  'butters': 'Manteiga',
  'mel': 'Mel',
  'honey': 'Mel',
  'açúcares': 'Açúcar',
  'sugars': 'Açúcar',
  'cafés': 'Café',
  'coffees': 'Café',
  'chás': 'Chá',
  'teas': 'Chá',
  'frutos': 'Fruta',
  'fruits': 'Fruta',
  'legumes': 'Legumes',
  'vegetables': 'Legumes',
  'snacks': 'Snack',
  'doces': 'Doce',
  'sweets': 'Doce',
  'sopas': 'Sopa',
  'soups': 'Sopa',
  'molhos': 'Molho',
  'sauces': 'Molho',
};

/// Returns a generic food name (e.g. "Leite", "Massa") from the product.
/// All products of the same type share this name; brand is stored separately.
String getGenericNameFromProduct(Product product) {
  final tags = product.categoriesTags ?? <String>[];
  final name = (product.productName ?? '').toLowerCase();
  final generic = (product.genericName ?? '').toLowerCase();

  for (final tag in tags) {
    final withoutLang = tag.contains(':') ? tag.split(':').last : tag;
    final key = withoutLang.toLowerCase().replaceAll('-', ' ');
    for (final entry in _categoryToGenericName.entries) {
      if (key == entry.key || key.startsWith('${entry.key} ') || key.contains(' ${entry.key}')) {
        return entry.value;
      }
    }
    final simple = withoutLang.toLowerCase();
    if (_categoryToGenericName.containsKey(simple)) {
      return _categoryToGenericName[simple]!;
    }
  }

  // Fallback: match product name / generic name to known types
  final combined = '$name $generic';
  for (final entry in _categoryToGenericName.entries) {
    if (combined.contains(entry.key) || combined.contains(entry.value.toLowerCase())) {
      return entry.value;
    }
  }

  // Last fallback: first word of product name, capitalized
  final full = (product.productName ?? product.genericName ?? 'Alimento').trim();
  if (full.isEmpty) return 'Alimento';
  final firstWord = full.split(RegExp(r'\s+')).first;
  if (firstWord.length <= 2) return full.length > 2 ? full : 'Alimento';
  return firstWord.substring(0, 1).toUpperCase() + firstWord.substring(1).toLowerCase();
}
