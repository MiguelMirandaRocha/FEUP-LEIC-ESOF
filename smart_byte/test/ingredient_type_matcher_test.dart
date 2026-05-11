import 'package:flutter_test/flutter_test.dart';
import 'package:openfoodfacts/openfoodfacts.dart';
import 'package:smart_byte/models/ingredient_type.dart';
import 'package:smart_byte/utils/ingredient_type_matcher.dart';
import 'package:smart_byte/utils/string_utils.dart';

void main() {
  group('String Utils', () {
    test('removeDiacritics', () {
      expect(removeDiacritics('áàâãäå'), 'aaaaaa');
      expect(removeDiacritics('çÇ'), 'cC');
      expect(removeDiacritics('Leite Meio Gordo'), 'Leite Meio Gordo');
      expect(removeDiacritics('Mãçã'), 'Maca');
    });

    test('normalizeAndTokenize', () {
      expect(normalizeAndTokenize('Mãçã verde!'), {'maca', 'verde'});
      expect(normalizeAndTokenize(' Leite  Mimosa. '), {'leite', 'mimosa'});
    });

    test('levenshteinDistance', () {
      expect(levenshteinDistance('leite', 'leite'), 0);
      expect(levenshteinDistance('leit', 'leite'), 1);
      expect(levenshteinDistance('leito', 'leite'), 1);
      expect(levenshteinDistance('maca', 'mac'), 1);
      expect(levenshteinDistance('queijo', 'quiejo'), 2); // Transposition is 2
    });
  });

  group('IngredientType Matcher', () {
    final catalog = [
      const IngredientType(id: '1', namePt: 'Leite', nameEn: 'Milk', tagId: 1, units: 'L'),
      const IngredientType(id: '2', namePt: 'Leite Meio Gordo', nameEn: 'Semi-skimmed Milk', tagId: 1, units: 'L'),
      const IngredientType(id: '3', namePt: 'Queijo Flamengo', nameEn: 'Flamengo Cheese', tagId: 2, units: 'g'),
      const IngredientType(id: '4', namePt: 'Manteiga', nameEn: 'Butter', tagId: 3, units: 'g'),
      const IngredientType(id: '5', namePt: 'Manteiga com Sal', nameEn: 'Salted Butter', tagId: 3, units: 'g'),
      const IngredientType(id: '6', namePt: 'Maçã', nameEn: 'Apple', tagId: 4, units: 'un'),
    ];

    test('Exact match in Portuguese', () {
      final p = Product(productName: 'Leite Meio Gordo');
      final match = matchIngredientTypeFromProduct(p, catalog);
      expect(match?.namePt, 'Leite Meio Gordo');
    });

    test('Exact match in English', () {
      final p = Product(productName: 'Salted Butter');
      final match = matchIngredientTypeFromProduct(p, catalog);
      expect(match?.namePt, 'Manteiga com Sal');
    });

    test('Extra words from brands (fallback) and typos', () {
      // "Leit" has 1 typo compared to "Leite" (len 5 -> 1 typo allowed).
      // "Gord" has 1 typo compared to "Gordo" (len 5 -> 1 typo allowed).
      final p = Product(productName: 'Leit Mimosa Meio Gord');
      final match = matchIngredientTypeFromProduct(p, catalog);
      expect(match?.namePt, 'Leite Meio Gordo');
    });

    test('Single word match vs multi-word match', () {
      // "Queijo" should match "Queijo" and not "Queijo Flamengo" because
      // "Queijo Flamengo" has 2 tokens and matching only 1 gives a score of 1*1/2 = 0.5 (rejected by threshold 0.6)
      final p = Product(productName: 'Queijo');
      final match = matchIngredientTypeFromProduct(p, catalog);
      // Wait, Queijo has id '3' but its name is 'Queijo Flamengo'. We don't have a 'Queijo' only.
      // So it will be rejected, which is expected behavior for partial matches.
      expect(match, isNull);
    });

    test('Matches generic name if product name is empty', () {
      final p = Product(productName: '', genericName: 'Maçãs frescas');
      final match = matchIngredientTypeFromProduct(p, catalog);
      expect(match?.namePt, 'Maçã');
    });

    test('Fallback to brands/categories if primary is poor', () {
      final p = Product(productName: 'BrandX', categoriesTags: ['manteiga', 'doces']);
      final match = matchIngredientTypeFromProduct(p, catalog);
      expect(match?.namePt, 'Manteiga');
    });

    test('No match', () {
      final p = Product(productName: 'Arroz');
      final match = matchIngredientTypeFromProduct(p, catalog);
      expect(match, isNull);
    });
  });
}
