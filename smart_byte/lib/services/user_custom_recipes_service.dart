import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/recipe.dart';

/// User-owned recipes: `users/{uid}/custom_recipes/{docId}`.
///
/// These documents are private to the owner (enforced via Firestore rules).
class UserCustomRecipesService {
  UserCustomRecipesService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> _col(String userId) =>
      _firestore.collection('users').doc(userId).collection('custom_recipes');

  bool get isSignedIn => _auth.currentUser != null;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('É necessário iniciar sessão para gerir receitas personalizadas.');
    }
    return uid;
  }

  /// Streams the signed-in user's custom recipes.
  Stream<List<Recipe>> watchMyCustomRecipes() {
    final uid = _uid;
    return _col(uid).snapshots().map((snap) {
      final list = snap.docs.map(Recipe.fromFirestore).toList(growable: false);
      final copy = [...list]
        ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      return copy;
    });
  }

  /// Create a custom recipe doc.
  ///
  /// Validation (required fields / ingredient existence) should be handled by the
  /// caller before invoking this method.
  Future<DocumentReference<Map<String, dynamic>>> addCustomRecipe({
    required Map<String, dynamic> recipeJson,
  }) async {
    final uid = _uid;
    return _col(uid).add(<String, dynamic>{
      ...recipeJson,
      'source': 'custom',
      'ownerId': uid,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateCustomRecipe({
    required String recipeId,
    required Map<String, dynamic> patch,
  }) async {
    final uid = _uid;
    await _col(uid).doc(recipeId).update(<String, dynamic>{
      ...patch,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteCustomRecipe(String recipeId) async {
    final uid = _uid;
    await _col(uid).doc(recipeId).delete();
  }
}

