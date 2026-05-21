import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:openfoodfacts/openfoodfacts.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../utils/generic_name.dart';
import '../models/ingredient_type.dart';

Map<String, dynamic>? _sourceProductDataWithoutImages(
  Map<String, dynamic>? raw,
) {
  if (raw == null) return null;
  final m = Map<String, dynamic>.from(raw);
  const keys = <String>[
    'image_url',
    'imageUrl',
    'image_front_url',
    'imageFrontUrl',
    'image_front_small_url',
    'image_small_url',
    'image_nutrition_url',
    'image_packaging_url',
    'image_ingredients_url',
  ];
  for (final k in keys) {
    m.remove(k);
  }
  m.remove('images');
  return m;
}

/// Service to add and list user foods in Firestore.
/// Path: users/{userId}/foods/{docId}
///
/// Foods are stored with a **generic name** (e.g. "Leite", "Massa") and **brand** (marca)
/// so that all milks are "Leite" with brand "Mimosa" or "Lactogal"; brand can be
/// filled automatically when scanning (from Open Food Facts) or added later.
class UserFoodsService {
  UserFoodsService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String get _currentUserId {
    return _auth.currentUser?.uid ?? 'local_user';
  }

  CollectionReference<Map<String, dynamic>> _foodsCol(String userId) =>
      _firestore.collection('users').doc(userId).collection('foods');

  /// Pantry item tied to the shared `ingredient_types` catalog (Firestore / CSV).
  ///
  /// Persists only curated [IngredientType.image] as `imageFrontUrl` when set.
  /// [sourceProductData] is stored without Open Food Facts image fields.
  Future<void> addIngredientTypeFood({
    required IngredientType type,
    String? brand,
    required String expiryDate,
    int quantity = 1,
    double? amount,
    String? barcode,
    Map<String, dynamic>? sourceProductData,
    required String source, // 'manual' | 'scan'
  }) async {
    final q = quantity < 1 ? 1 : quantity;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    DateTime? expiry;
    final parts = expiryDate.split('/');
    if (parts.length == 3) {
      final d = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final y = int.tryParse(parts[2]);
      if (d != null && m != null && y != null) {
        expiry = DateTime(y, m, d);
      }
    }
    final bool isExpired = expiry != null && expiry.isBefore(today);

    final base = <String, dynamic>{
      'ingredientTypeId': type.id,
      'name_pt': type.namePt,
      'name_en': type.nameEn,
      'tag_id': type.tagId,
      'units': type.units,
      ...?(amount != null ? {'amount': amount} : null),
      ...?((type.suggestedShelfLifeDays != null)
          ? {'suggestedShelfLifeDays': type.suggestedShelfLifeDays}
          : null),
      'name': type.namePt,
      'brand': (brand != null && brand.trim().isNotEmpty) ? brand.trim() : null,
      'expiryDate': expiryDate,
      'barcode': (barcode != null && barcode.trim().isNotEmpty) ? barcode.trim() : null,
      ...?((type.image != null && type.image!.trim().isNotEmpty)
          ? {'imageFrontUrl': type.image!.trim()}
          : null),
      'source': source,
      'addedAt': FieldValue.serverTimestamp(),
      'tags': isExpired ? ['Expired'] : [],
      ...?((sourceProductData != null)
          ? {
              'sourceProductData':
                  _sourceProductDataWithoutImages(sourceProductData),
            }
          : null),
    };

    final batch = _firestore.batch();
    final col = _foodsCol(_currentUserId);
    for (var i = 0; i < q; i++) {
      batch.set(col.doc(), base);
    }
    await batch.commit();
  }

  /// Adds a product. Stores **genericName** (e.g. Leite, Massa) and **brand** (marca).
  Future<void> addFood(String barcode, Product product, {String? expiryDate}) async {
    final genericName = getGenericNameFromProduct(product);
    final brand = product.brands?.trim();
    final doc = <String, dynamic>{
      'genericName': genericName,
      'brand': brand?.isNotEmpty == true ? brand : null,
      'barcode': barcode.isNotEmpty ? barcode : null,
      'productName': product.productName,
      'expiryDate': expiryDate ?? product.expirationDate,
      'addedAt': FieldValue.serverTimestamp(),
    };
    await _foodsCol(_currentUserId).add(doc);
  }

  /// Removes a single pantry item by its Firestore document ID.
  Future<void> deleteFood(String foodId) async {
    await _foodsCol(_currentUserId).doc(foodId).delete();
  }

  /// Removes multiple pantry items in a single operation.
  Future<void> deleteFoods(List<String> foodIds) async {
    final batch = _firestore.batch();
    final col = _foodsCol(_currentUserId);
    for (final id in foodIds) {
      batch.delete(col.doc(id));
    }
    await batch.commit();
  }

  /// Stream of all foods in the user's pantry.
  ///
  /// No server-side [orderBy]: avoids composite-index delays, documents missing
  /// `addedAt`, and long waits on cold start. Sort in the UI instead.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchFoods() =>
      _foodsCol(_currentUserId).snapshots();
}
