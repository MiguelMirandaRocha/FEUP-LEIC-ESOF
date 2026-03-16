import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:openfoodfacts/openfoodfacts.dart';

/// Temporary user ID until authentication is implemented.
const String kLocalUserId = 'local_user';

/// Service to add and list user foods in Firestore.
/// Path: users/{userId}/foods/{docId}
class UserFoodsService {
  UserFoodsService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _foodsCol(String userId) =>
      _firestore.collection('users').doc(userId).collection('foods');

  /// Adds a product to the user's food list.
  /// [expiryDate] can come from the API (product.expirationDate) or from the user (date picker).
  /// The barcode identifies the product only; expiry is not available from barcode, so user input is used when API has none.
  Future<void> addFood(String barcode, Product product, {String? expiryDate}) async {
    final productMap = product.toJson();
    final doc = <String, dynamic>{
      'barcode': barcode,
      'productName': product.productName,
      'brands': product.brands,
      'imageFrontUrl': product.imageFrontUrl,
      'expiryDate': expiryDate ?? product.expirationDate,
      'addedAt': FieldValue.serverTimestamp(),
      'productData': productMap,
    };
    await _foodsCol(kLocalUserId).add(doc);
  }

  /// Stream of the user's foods, ordered by addedAt descending.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchFoods(String userId) =>
      _foodsCol(userId)
          .orderBy('addedAt', descending: true)
          .snapshots();
}
