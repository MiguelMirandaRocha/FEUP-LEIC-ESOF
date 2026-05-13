import 'package:flutter_test/flutter_test.dart';

import 'package:smart_byte/models/ingredient_type.dart';
import 'package:smart_byte/utils/ingredient_name_conflict.dart';

IngredientType _type(String id, String namePt, String nameEn) => IngredientType(
      id: id,
      namePt: namePt,
      nameEn: nameEn,
      tagId: 1,
      units: 'g',
    );

void main() {
  group('normalizeIngredientDisplayName', () {
    test('lowercases and trims', () {
      expect(normalizeIngredientDisplayName('  Leite  '), 'leite');
      expect(normalizeIngredientDisplayName('QUEIJO'), 'queijo');
      expect(normalizeIngredientDisplayName(''), '');
    });
  });

  group('hasIngredientNameConflict', () {
    final catalog = [
      _type('1', 'Leite', 'Milk'),
      _type('2', 'Queijo', 'Cheese'),
    ];

    test('returns false for names not in catalog', () {
      expect(
        hasIngredientNameConflict(namePt: 'Manteiga', nameEn: 'Butter', catalog: catalog),
        isFalse,
      );
    });

    test('detects PT name collision (case-insensitive)', () {
      expect(
        hasIngredientNameConflict(namePt: 'LEITE', nameEn: 'NewEn', catalog: catalog),
        isTrue,
      );
    });

    test('detects EN name collision (case-insensitive)', () {
      expect(
        hasIngredientNameConflict(namePt: 'NewPt', nameEn: 'milk', catalog: catalog),
        isTrue,
      );
    });

    test('PT input matching an EN catalog field is a conflict', () {
      expect(
        hasIngredientNameConflict(namePt: 'milk', nameEn: 'Something', catalog: catalog),
        isTrue,
      );
    });

    test('EN input matching a PT catalog field is a conflict', () {
      expect(
        hasIngredientNameConflict(namePt: 'Something', nameEn: 'leite', catalog: catalog),
        isTrue,
      );
    });

    test('returns true when both names are empty', () {
      expect(
        hasIngredientNameConflict(namePt: '', nameEn: '', catalog: catalog),
        isTrue,
      );
    });

    test('returns false on empty catalog', () {
      expect(
        hasIngredientNameConflict(namePt: 'Tofu', nameEn: 'Tofu', catalog: []),
        isFalse,
      );
    });

    test('excludeIngredientId skips the excluded entry', () {
      expect(
        hasIngredientNameConflict(
          namePt: 'Leite',
          nameEn: 'Milk',
          catalog: catalog,
          excludeIngredientId: '1',
        ),
        isFalse,
      );
    });

    test('excludeIngredientId does not skip other entries', () {
      expect(
        hasIngredientNameConflict(
          namePt: 'Queijo',
          nameEn: 'Cheese',
          catalog: catalog,
          excludeIngredientId: '1',
        ),
        isTrue,
      );
    });
  });
}
