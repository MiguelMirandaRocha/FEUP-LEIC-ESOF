import 'package:flutter_test/flutter_test.dart';
import 'package:smart_byte/constants/catalog_images.dart';
import 'package:smart_byte/models/ingredient_type.dart';

void main() {
  test('displayImage uses placeholder when image is null or blank', () {
    const a = IngredientType(
      id: '1',
      namePt: 'A',
      nameEn: 'B',
      tagId: 1,
      units: 'g',
    );
    expect(a.displayImage, CatalogImages.ingredientPlaceholderAsset);

    const b = IngredientType(
      id: '1',
      namePt: 'A',
      nameEn: 'B',
      tagId: 1,
      units: 'g',
      image: '   ',
    );
    expect(b.displayImage, CatalogImages.ingredientPlaceholderAsset);
  });

  test('displayImage returns trimmed curated URL', () {
    const c = IngredientType(
      id: '1',
      namePt: 'A',
      nameEn: 'B',
      tagId: 1,
      units: 'g',
      image: ' https://x.example/z.png ',
    );
    expect(c.displayImage, 'https://x.example/z.png');
  });
}
