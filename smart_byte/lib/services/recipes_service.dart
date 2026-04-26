import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/recipe.dart';

/// Read-only access to the global recipe catalog.
///
/// Collection: `recipes/{recipeId}`
class RecipesService {
  RecipesService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _recipes =>
      _firestore.collection('recipes');

  /// Streams the full catalog. Sorting is client-side to avoid index friction.
  Stream<List<Recipe>> watchRecipes() {
    return _recipes.snapshots().map((snap) {
      final list = snap.docs.map(Recipe.fromFirestore).toList(growable: false);
      final copy = [...list]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      return copy;
    });
  }

  /// One-shot fetch of the full catalog.
  Future<List<Recipe>> fetchRecipes() async {
    final snap = await _recipes.get();
    final list = snap.docs.map(Recipe.fromFirestore).toList(growable: false);
    final copy = [...list]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return copy;
  }

  /// Convenience guard for screens that should only show recipes to signed-in users.
  bool get isSignedIn => _auth.currentUser != null;
}

