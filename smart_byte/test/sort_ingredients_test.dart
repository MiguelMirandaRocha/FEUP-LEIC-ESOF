import 'package:flutter_test/flutter_test.dart';
import 'package:smart_byte/models/ingredient_type.dart';
import 'package:smart_byte/utils/ingredient_catalog_order.dart';

void main() {
  group('sortIngredients Unit Tests', () {
    test('numeric ids are sorted ascending', () {
      final items = [
        const IngredientType(
          id: '10',
          namePt: 'Dez',
          nameEn: 'Ten',
          tagId: 1,
          units: 'un',
        ),
        const IngredientType(
          id: '2',
          namePt: 'Dois',
          nameEn: 'Two',
          tagId: 1,
          units: 'un',
        ),
        const IngredientType(
          id: '1',
          namePt: 'Um',
          nameEn: 'One',
          tagId: 1,
          units: 'un',
        ),
      ];

      items.sort(compareIngredientTypesCatalogOrder);

      expect(items.map((e) => e.id).toList(), ['1', '2', '10']);
    });

    test('numeric ids come before non-numeric custom ids', () {
      final items = [
        const IngredientType(
          id: 'custom_abc',
          namePt: 'Banana',
          nameEn: 'Banana',
          tagId: 3,
          units: 'un',
          isCustom: true,
        ),
        const IngredientType(
          id: '2',
          namePt: 'Arroz',
          nameEn: 'Rice',
          tagId: 9,
          units: 'kg',
        ),
        const IngredientType(
          id: '1',
          namePt: 'Feijão',
          nameEn: 'Beans',
          tagId: 9,
          units: 'kg',
        ),
      ];

      items.sort(compareIngredientTypesCatalogOrder);

      expect(items.map((e) => e.id).toList(), ['1', '2', 'custom_abc']);
    });

    test('non-numeric ids are sorted by Portuguese name (case-insensitive)', () {
      final items = [
        const IngredientType(
          id: 'x1',
          namePt: 'banana',
          nameEn: 'Banana',
          tagId: 3,
          units: 'un',
          isCustom: true,
        ),
        const IngredientType(
          id: 'x2',
          namePt: 'Abacate',
          nameEn: 'Avocado',
          tagId: 3,
          units: 'un',
          isCustom: true,
        ),
        const IngredientType(
          id: 'x3',
          namePt: 'Cenoura',
          nameEn: 'Carrot',
          tagId: 4,
          units: 'un',
          isCustom: true,
        ),
      ];

      items.sort(compareIngredientTypesCatalogOrder);

      expect(items.map((e) => e.id).toList(), ['x2', 'x1', 'x3']);
    });
  });
}

