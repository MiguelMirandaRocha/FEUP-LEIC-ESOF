import 'package:openfoodfacts/openfoodfacts.dart';

/// A simple wrapper service around OpenFoodFacts API to allow for easy mocking in tests.
class BarcodeApiService {
  const BarcodeApiService();

  /// Fetches product details for a given barcode from OpenFoodFacts.
  Future<ProductResultV3> getProduct(String barcode, {User? user, ProductQueryConfiguration? configuration}) async {
    final queryConfig = configuration ?? ProductQueryConfiguration(
      barcode,
      version: ProductQueryVersion.v3,
      fields: [
        ProductField.NAME,
        ProductField.GENERIC_NAME,
        ProductField.BRANDS,
        ProductField.CATEGORIES_TAGS,
        ProductField.EXPIRATION_DATE,
        ProductField.IMAGE_FRONT_URL,
      ],
      language: OpenFoodFactsLanguage.PORTUGUESE,
      country: OpenFoodFactsCountry.PORTUGAL,
    );
    
    return OpenFoodAPIClient.getProductV3(queryConfig, user: user);
  }
}
