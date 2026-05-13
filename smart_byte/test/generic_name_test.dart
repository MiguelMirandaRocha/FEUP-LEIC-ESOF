import 'package:flutter_test/flutter_test.dart';
import 'package:openfoodfacts/openfoodfacts.dart';

import 'package:smart_byte/utils/generic_name.dart';

void main() {
  group('getGenericNameFromProduct', () {
    test('maps a Portuguese category tag to its generic name', () {
      final p = Product()..categoriesTags = ['pt:leites'];
      expect(getGenericNameFromProduct(p), 'Leite');
    });

    test('maps an English category tag to its generic name', () {
      final p = Product()..categoriesTags = ['en:milks'];
      expect(getGenericNameFromProduct(p), 'Leite');
    });

    test('strips the language prefix before matching', () {
      final p = Product()..categoriesTags = ['fr:lait'];
      expect(getGenericNameFromProduct(p), 'Leite');
    });

    test('matches multiple category tags and returns first hit', () {
      final p = Product()..categoriesTags = ['en:foods', 'pt:queijos'];
      expect(getGenericNameFromProduct(p), 'Queijo');
    });

    test('falls back to product name keyword match', () {
      final p = Product()
        ..categoriesTags = []
        ..productName = 'Iogurte Natural Bio';
      expect(getGenericNameFromProduct(p), 'Iogurte');
    });

    test('falls back to generic name keyword match', () {
      final p = Product()
        ..categoriesTags = []
        ..productName = 'Produto X'
        ..genericName = 'queijo curado';
      expect(getGenericNameFromProduct(p), 'Queijo');
    });

    test('last fallback: capitalises first word of product name', () {
      final p = Product()
        ..categoriesTags = []
        ..productName = 'batatas fritas';
      expect(getGenericNameFromProduct(p), 'Batatas');
    });

    test('returns Alimento when product name is null and no tags match', () {
      final p = Product()..categoriesTags = [];
      expect(getGenericNameFromProduct(p), 'Alimento');
    });

    test('returns Alimento when product name is empty', () {
      final p = Product()
        ..categoriesTags = []
        ..productName = '';
      expect(getGenericNameFromProduct(p), 'Alimento');
    });

    test('returns Alimento when first word is 1-2 chars and full name is also short', () {
      final p = Product()
        ..categoriesTags = []
        ..productName = 'to';
      expect(getGenericNameFromProduct(p), 'Alimento');
    });

    test('returns full name when first word is short but rest of name is longer', () {
      final p = Product()
        ..categoriesTags = []
        ..productName = 'it cream';
      expect(getGenericNameFromProduct(p), 'it cream');
    });

    test('null categoriesTags is treated as empty', () {
      final p = Product()
        ..categoriesTags = null
        ..productName = 'Mel de Abelha';
      expect(getGenericNameFromProduct(p), 'Mel');
    });

    test('uses genericName as last-fallback source when productName is null', () {
      final p = Product()
        ..categoriesTags = []
        ..genericName = 'massa espaguete';
      expect(getGenericNameFromProduct(p), 'Massa');
    });
  });
}
