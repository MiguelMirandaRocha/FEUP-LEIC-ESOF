import 'package:flutter_test/flutter_test.dart';

import 'package:smart_byte/models/ingredient_type.dart';
import 'package:smart_byte/utils/ingredient_catalog_order.dart';

IngredientType _t(String id, String namePt) =>
    IngredientType(id: id, namePt: namePt, nameEn: '', tagId: 0, units: '');

void main() {
  group('compareIngredientTypesCatalogOrder', () {
    test('sorts two numeric ids in ascending numeric order', () {
      expect(compareIngredientTypesCatalogOrder(_t('2', 'B'), _t('10', 'A')), isNegative);
      expect(compareIngredientTypesCatalogOrder(_t('10', 'A'), _t('2', 'B')), isPositive);
    });

    test('equal numeric ids return 0', () {
      expect(compareIngredientTypesCatalogOrder(_t('5', 'X'), _t('5', 'Y')), isZero);
    });

    test('numeric id sorts before a string id', () {
      expect(compareIngredientTypesCatalogOrder(_t('1', 'A'), _t('abc', 'B')), isNegative);
    });

    test('string id sorts after a numeric id', () {
      expect(compareIngredientTypesCatalogOrder(_t('abc', 'B'), _t('1', 'A')), isPositive);
    });

    test('two string ids sort alphabetically by namePt', () {
      expect(
        compareIngredientTypesCatalogOrder(_t('abc', 'Arroz'), _t('def', 'Batata')),
        isNegative,
      );
      expect(
        compareIngredientTypesCatalogOrder(_t('def', 'Batata'), _t('abc', 'Arroz')),
        isPositive,
      );
    });

    test('two string ids with same namePt return 0', () {
      expect(
        compareIngredientTypesCatalogOrder(_t('abc', 'Leite'), _t('xyz', 'Leite')),
        isZero,
      );
    });

    test('alphabetical comparison is case-insensitive', () {
      expect(
        compareIngredientTypesCatalogOrder(_t('a', 'ARROZ'), _t('b', 'batata')),
        isNegative,
      );
    });
  });
}
