import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';

import '../constants/catalog_images.dart';

/// Shared catalog row: `ingredient_types` in Firestore / CSV seed.
class IngredientType {
  const IngredientType({
    required this.id,
    required this.namePt,
    required this.nameEn,
    required this.tagId,
    required this.units,
    this.image,
    this.suggestedShelfLifeDays,
    this.isCustom = false,
  });

  final String id;
  final String namePt;
  final String nameEn;
  final int tagId;
  final String units;
  final String? image;
  final int? suggestedShelfLifeDays;
  /// True when loaded from `users/{uid}/custom_ingredient_types` (`source: custom`).
  final bool isCustom;

  String get displayLabel => namePt;

  /// Curated catalog URL/asset, or the bundled neutral placeholder.
  String get displayImage {
    final v = image?.trim();
    if (v != null && v.isNotEmpty) return v;
    return CatalogImages.ingredientPlaceholderAsset;
  }

  factory IngredientType.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data();
    if (d == null) {
      return IngredientType(
        id: doc.id,
        namePt: '',
        nameEn: '',
        tagId: 0,
        units: '',
        suggestedShelfLifeDays: null,
        isCustom: false,
      );
    }
    return IngredientType(
      id: doc.id,
      namePt: d['name_pt'] as String? ?? '',
      nameEn: d['name_en'] as String? ?? '',
      tagId: (d['tag_id'] as num?)?.toInt() ?? 0,
      units: d['units'] as String? ?? '',
      image: d['image'] as String?,
      suggestedShelfLifeDays: (d['suggestedShelfLifeDays'] as num?)?.toInt(),
      isCustom: (d['source'] as String?) == 'custom',
    );
  }

  /// Parses [smart_byte/lib/db_ingredient/ingredient_types.csv] from asset string.
  static List<IngredientType> parseCsv(String raw) {
    final table = const CsvToListConverter(
      shouldParseNumbers: false,
    ).convert(raw);
    if (table.length < 2) return [];

    final header = table.first.map((c) => c.toString().trim()).toList();
    int col(String name) => header.indexOf(name);

    final iId = col('id');
    final iPt = col('name_pt');
    final iEn = col('name_en');
    final iTag = col('tag_id');
    final iUnits = col('units');
    final iImage = col('image');
    final iShelf = col('suggested_shelf_life_days');
    if (iId < 0 || iPt < 0 || iEn < 0 || iTag < 0 || iUnits < 0) {
      return [];
    }

    final out = <IngredientType>[];
    for (var r = 1; r < table.length; r++) {
      final row = table[r];
      if (row.isEmpty || row.every((e) => e.toString().trim().isEmpty)) {
        continue;
      }
      String cell(int i) =>
          i < 0 || i >= row.length ? '' : row[i].toString().trim();

      final shelfRaw = iShelf >= 0 ? cell(iShelf) : '';
      final shelf = int.tryParse(shelfRaw);

      out.add(
        IngredientType(
          id: cell(iId),
          namePt: cell(iPt),
          nameEn: cell(iEn),
          tagId: int.tryParse(cell(iTag)) ?? 0,
          units: cell(iUnits),
          image: iImage >= 0 ? cell(iImage).isEmpty ? null : cell(iImage) : null,
          suggestedShelfLifeDays: shelf,
        ),
      );
    }
    out.sort((a, b) => int.parse(a.id).compareTo(int.parse(b.id)));
    return out;
  }
}
