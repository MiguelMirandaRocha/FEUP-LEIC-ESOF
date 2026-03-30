import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:openfoodfacts/openfoodfacts.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../utils/generic_name.dart';
import '../models/predefined_food.dart';

/// Service to add and list user foods in Firestore.
/// Path: users/{userId}/foods/{docId}
///
/// Foods are stored with a **generic name** (e.g. "Leite", "Massa") and **brand** (marca)
/// so that all milks are "Leite" with brand "Mimosa" or "Lactogal"; brand can be
/// filled automatically when scanning (from Open Food Facts) or added later.
class UserFoodsService {
  UserFoodsService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  String get _currentUserId {
    return FirebaseAuth.instance.currentUser?.uid ?? 'local_user';
  }

  CollectionReference<Map<String, dynamic>> _foodsCol(String userId) =>
      _firestore.collection('users').doc(userId).collection('foods');

  Future<void> addPredefinedFood({
    required PredefinedFood food,
    String? brand,
    required String expiryDate,
    int quantity = 1,
    String? barcode,
    String? imageFrontUrl,
    Map<String, dynamic>? sourceProductData,
    required String source, // 'manual' | 'scan'
  }) async {
    final q = quantity < 1 ? 1 : quantity;
    final base = <String, dynamic>{
      'catalogKey': food.key,
      'name': food.name,
      'tags': food.tags,
      'brand': (brand != null && brand.trim().isNotEmpty) ? brand.trim() : null,
      'expiryDate': expiryDate,
      'barcode': (barcode != null && barcode.trim().isNotEmpty) ? barcode.trim() : null,
      'imageFrontUrl': (imageFrontUrl != null && imageFrontUrl.trim().isNotEmpty) ? imageFrontUrl.trim() : null,
      'source': source,
      'addedAt': FieldValue.serverTimestamp(),
      ...?((sourceProductData != null) ? {'sourceProductData': sourceProductData} : null),
    };

    // Store each unit as a separate document (not "xN") as requested.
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
      'imageFrontUrl': product.imageFrontUrl,
      'expiryDate': expiryDate ?? product.expirationDate,
      'addedAt': FieldValue.serverTimestamp(),
    };
    await _foodsCol(_currentUserId).add(doc);
  }

  /// Stream of the user's foods, ordered by addedAt descending.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchFoods() =>
      _foodsCol(_currentUserId)
          .orderBy('addedAt', descending: true)
          .snapshots();
}
