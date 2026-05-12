import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';

import '../models/recipe.dart';

/// Access to the recipe catalog (global + optionally user custom).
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

  CollectionReference<Map<String, dynamic>> _customRecipesCol(String userId) =>
      _firestore.collection('users').doc(userId).collection('custom_recipes');

  /// Streams the catalog:
  /// - always includes global `recipes`
  /// - when [userId] is provided, merges with `users/{uid}/custom_recipes`
  ///
  /// Sorting is client-side to avoid index friction.
  Stream<List<Recipe>> watchRecipes({String? userId}) {
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? subGlobal;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? subCustom;

    var global = <Recipe>[];
    var custom = <Recipe>[];

    late final StreamController<List<Recipe>> controller;
    void emit() {
      if (controller.isClosed) return;
      final merged = <Recipe>[...global, ...custom]
        ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      controller.add(merged);
    }

    controller = StreamController<List<Recipe>>(
      onListen: () {
        subGlobal = _recipes.snapshots().listen(
          (snap) {
            global = snap.docs.map(Recipe.fromFirestore).toList(growable: false);
            emit();
          },
          onError: controller.addError,
        );

        if (userId != null && userId.trim().isNotEmpty) {
          subCustom = _customRecipesCol(userId).snapshots().listen(
            (snap) {
              custom = snap.docs.map(Recipe.fromFirestore).toList(growable: false);
              emit();
            },
            onError: controller.addError,
          );
        }
      },
      onCancel: () async {
        await subGlobal?.cancel();
        await subCustom?.cancel();
      },
    );

    return controller.stream;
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

