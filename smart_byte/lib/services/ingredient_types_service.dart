import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

import '../models/ingredient_tag.dart';
import '../models/ingredient_type.dart';
import '../utils/ingredient_catalog_order.dart';

/// Loads the global `ingredient_types` catalog from Firestore, with bundled CSV fallback.
/// Optionally merges the signed-in user's `custom_ingredient_types` subcollection.
class IngredientTypesService {
  IngredientTypesService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  List<IngredientType>? _bundledCache;
  List<IngredientTag>? _bundledTagsCache;

  /// Unidades mínimas para UI (picker) e fallback se o Firestore não responder a tempo.
  static const List<String> fallbackPickerUnits = [
    'g',
    'kg',
    'ml',
    'L',
    'un',
    'fatias',
  ];

  /// Static tags from asset (offline / empty Firestore `tags`).
  Future<List<IngredientTag>> loadBundledTags() async {
    if (_bundledTagsCache != null) return _bundledTagsCache!;
    try {
      final raw = await rootBundle.loadString('lib/db_ingredient/tags.csv');
      final parsed = IngredientTag.parseTagsCsv(raw);
      _bundledTagsCache =
          parsed.isNotEmpty ? parsed : IngredientTag.fallbackCatalog;
    } catch (_) {
      _bundledTagsCache = IngredientTag.fallbackCatalog;
    }
    return _bundledTagsCache!;
  }

  /// Tags: **merge** do CSV embebido com `tags` no Firestore (por `id`).
  ///
  /// Se o Firestore tiver só um doc (ex.: só "Other"), o utilizador ainda vê
  /// todas as categorias do catálogo local; nomes do Firestore sobrescrevem
  /// quando existem e são não vazios.
  Future<List<IngredientTag>> fetchIngredientTags() async {
    final bundled = await loadBundledTags();
    final base = bundled.isNotEmpty ? bundled : IngredientTag.fallbackCatalog;
    final byId = <int, IngredientTag>{for (final t in base) t.id: t};

    try {
      final snap = await _firestore.collection('tags').get();
      for (final doc in snap.docs) {
        final t = IngredientTag.fromFirestore(doc);
        if (t.id <= 0) continue;
        if (t.name.trim().isEmpty) continue;
        byId[t.id] = t;
      }
    } catch (e) {
      if (_isPermissionDenied(e)) {
        return base;
      }
      rethrow;
    }

    final out = byId.values.toList()..sort((a, b) => a.id.compareTo(b.id));
    return out.isNotEmpty ? out : IngredientTag.fallbackCatalog;
  }

  /// Distinct `units` values from the resolved global catalog, plus sensible defaults.
  Future<List<String>> fetchDistinctUnits() async {
    final catalog = await _resolvedGlobalCatalog();
    final set = <String>{...fallbackPickerUnits};
    for (final t in catalog) {
      final u = t.units.trim();
      if (u.isNotEmpty) set.add(u);
    }
    final out = set.toList()..sort();
    return out;
  }

  /// Static catalog from app asset (offline / empty Firestore).
  Future<List<IngredientType>> loadBundledCatalog() async {
    if (_bundledCache != null) return _bundledCache!;
    final raw = await rootBundle.loadString(
      'lib/db_ingredient/ingredient_types.csv',
    );
    _bundledCache = IngredientType.parseCsv(raw);
    return _bundledCache!;
  }

  /// Global catalog only: Firestore if non-empty, else bundled CSV.
  Future<List<IngredientType>> _resolvedGlobalCatalog() async {
    try {
      final snap = await _firestore.collection('ingredient_types').get();
      if (snap.docs.isNotEmpty) {
        final list =
            snap.docs.map(IngredientType.fromFirestore).toList(growable: false);
        list.sort(compareIngredientTypesCatalogOrder);
        return list;
      }
    } catch (e) {
      if (_isPermissionDenied(e)) {
        return loadBundledCatalog();
      }
      rethrow;
    }
    return loadBundledCatalog();
  }

  /// Defaults (global) + this user's custom rows — for uniqueness checks before create.
  Future<List<IngredientType>> loadCatalogForCustomIngredientUniqueness(
    String userId,
  ) async {
    final defaults = await _resolvedGlobalCatalog();
    final snap = await _firestore
        .collection('users')
        .doc(userId)
        .collection('custom_ingredient_types')
        .get();
    final customs =
        snap.docs.map(IngredientType.fromFirestore).toList(growable: false);
    return [...defaults, ...customs];
  }

  /// One-shot fetch from Firestore (no listener).
  Future<List<IngredientType>> fetchIngredientTypes() async {
    try {
      final snap = await _firestore.collection('ingredient_types').get();
      if (snap.docs.isEmpty) return loadBundledCatalog();
      final list =
          snap.docs.map(IngredientType.fromFirestore).toList(growable: false);
      list.sort(compareIngredientTypesCatalogOrder);
      return list;
    } catch (e) {
      if (_isPermissionDenied(e)) {
        return loadBundledCatalog();
      }
      rethrow;
    }
  }

  /// Emits merged list: global (bundled → Firestore when non-empty) + user customs when [userId] is set.
  /// Falls back silently on global stream if [permission-denied] (keeps bundled global part).
  Stream<List<IngredientType>> watchIngredientTypes({String? userId}) {
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? subGlobal;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? subCustom;

    var global = <IngredientType>[];
    var custom = <IngredientType>[];
    var bootstrapped = false;

    late final StreamController<List<IngredientType>> controller;
    controller = StreamController<List<IngredientType>>(
      onListen: () {
        unawaited((() async {
          global = await loadBundledCatalog();
          bootstrapped = true;
          _emitMerged(controller, global, custom);

          subGlobal =
              _firestore.collection('ingredient_types').snapshots().listen(
            (snap) {
              if (snap.docs.isNotEmpty) {
                global = snap.docs.map(IngredientType.fromFirestore).toList();
                global.sort(compareIngredientTypesCatalogOrder);
              }
              if (bootstrapped) _emitMerged(controller, global, custom);
            },
            onError: (Object e, StackTrace st) {
              if (_isPermissionDenied(e)) {
                if (bootstrapped) _emitMerged(controller, global, custom);
              } else if (!controller.isClosed) {
                controller.addError(e, st);
              }
            },
          );

          if (userId != null && userId.isNotEmpty) {
            subCustom = _firestore
                .collection('users')
                .doc(userId)
                .collection('custom_ingredient_types')
                .snapshots()
                .listen(
              (snap) {
                custom =
                    snap.docs.map(IngredientType.fromFirestore).toList();
                if (bootstrapped) _emitMerged(controller, global, custom);
              },
              onError: (Object e, StackTrace st) {
                if (!controller.isClosed) controller.addError(e, st);
              },
            );
          }
        })());
      },
      onCancel: () {
        subGlobal?.cancel();
        subCustom?.cancel();
      },
    );

    return controller.stream;
  }

  static void _emitMerged(
    StreamController<List<IngredientType>> controller,
    List<IngredientType> global,
    List<IngredientType> custom,
  ) {
    if (controller.isClosed) return;
    final merged = [...global, ...custom]..sort(compareIngredientTypesCatalogOrder);
    controller.add(merged);
  }

  static bool _isPermissionDenied(Object e) {
    if (e is FirebaseException && e.code == 'permission-denied') return true;
    return e.toString().contains('permission-denied');
  }
}
