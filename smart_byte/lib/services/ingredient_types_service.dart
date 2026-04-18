import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

import '../models/ingredient_type.dart';

/// Loads the global `ingredient_types` catalog from Firestore, with bundled CSV fallback.
class IngredientTypesService {
  IngredientTypesService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  List<IngredientType>? _bundledCache;

  /// Static catalog from app asset (offline / empty Firestore).
  Future<List<IngredientType>> loadBundledCatalog() async {
    if (_bundledCache != null) return _bundledCache!;
    final raw = await rootBundle.loadString(
      'lib/db_ingredient/ingredient_types.csv',
    );
    _bundledCache = IngredientType.parseCsv(raw);
    return _bundledCache!;
  }

  /// One-shot fetch from Firestore (no listener).
  Future<List<IngredientType>> fetchIngredientTypes() async {
    try {
      final snap = await _firestore.collection('ingredient_types').get();
      if (snap.docs.isEmpty) return loadBundledCatalog();
      final list =
          snap.docs.map(IngredientType.fromFirestore).toList(growable: false);
      list.sort((a, b) => int.parse(a.id).compareTo(int.parse(b.id)));
      return list;
    } catch (e) {
      if (_isPermissionDenied(e)) {
        return loadBundledCatalog();
      }
      rethrow;
    }
  }

  /// Emits bundled CSV first, then Firestore updates when allowed.
  /// Falls back silently if [permission-denied] (rules must allow read on `ingredient_types`).
  Stream<List<IngredientType>> watchIngredientTypes() async* {
    yield await loadBundledCatalog();

    try {
      await for (final snap in _firestore.collection('ingredient_types').snapshots()) {
        if (snap.docs.isNotEmpty) {
          final list =
              snap.docs.map(IngredientType.fromFirestore).toList(growable: false);
          list.sort((a, b) => int.parse(a.id).compareTo(int.parse(b.id)));
          yield list;
        }
      }
    } catch (e) {
      if (_isPermissionDenied(e)) {
        return;
      }
      rethrow;
    }
  }

  static bool _isPermissionDenied(Object e) {
    if (e is FirebaseException && e.code == 'permission-denied') return true;
    return e.toString().contains('permission-denied');
  }
}
