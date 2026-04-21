import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';

/// Row from `tags` in Firestore or `tags.csv` (id, name).
class IngredientTag {
  const IngredientTag({required this.id, required this.name});

  final int id;
  final String name;

  /// Espelho de [tags.csv] — usado se o asset falhar ou o Firestore tiver só parte das tags.
  static const List<IngredientTag> fallbackCatalog = [
    IngredientTag(id: 1, name: 'Meat'),
    IngredientTag(id: 2, name: 'Fish'),
    IngredientTag(id: 3, name: 'Fruit'),
    IngredientTag(id: 4, name: 'Vegetable'),
    IngredientTag(id: 5, name: 'Snack'),
    IngredientTag(id: 6, name: 'Drink'),
    IngredientTag(id: 7, name: 'Sauce'),
    IngredientTag(id: 8, name: 'Dairy'),
    IngredientTag(id: 9, name: 'Other'),
  ];

  factory IngredientTag.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data();
    final id = int.tryParse(doc.id) ?? (d?['id'] as num?)?.toInt() ?? 0;
    final name = d?['name'] as String? ?? '';
    return IngredientTag(id: id, name: name);
  }

  static List<IngredientTag> parseTagsCsv(String raw) {
    final table = const CsvToListConverter(
      shouldParseNumbers: false,
    ).convert(raw);
    if (table.length < 2) return [];

    final header = table.first
        .map((c) => c.toString().trim().replaceAll('\ufeff', ''))
        .toList();
    int col(String name) => header.indexOf(name);

    final iId = col('id');
    final iName = col('name');
    if (iId < 0 || iName < 0) return [];

    final out = <IngredientTag>[];
    for (var r = 1; r < table.length; r++) {
      final row = table[r];
      if (row.isEmpty || row.every((e) => e.toString().trim().isEmpty)) {
        continue;
      }
      String cell(int i) =>
          i < 0 || i >= row.length ? '' : row[i].toString().trim();
      final id = int.tryParse(cell(iId)) ?? 0;
      final name = cell(iName);
      if (name.isEmpty) continue;
      out.add(IngredientTag(id: id, name: name));
    }
    out.sort((a, b) => a.id.compareTo(b.id));
    return out;
  }
}
