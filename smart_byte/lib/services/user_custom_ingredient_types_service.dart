import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/ingredient_type.dart';
import '../utils/ingredient_name_conflict.dart';

/// User-owned ingredient definitions: `users/{uid}/custom_ingredient_types/{docId}`.
/// Not visible to other users; not part of the global `ingredient_types` collection.
class UserCustomIngredientTypesService {
  UserCustomIngredientTypesService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> _col(String userId) =>
      _firestore.collection('users').doc(userId).collection('custom_ingredient_types');

  /// Validates names against [fullCatalog] (defaults + this user's customs), then creates a doc.
  Future<void> addCustomIngredientType({
    required List<IngredientType> fullCatalog,
    required String namePt,
    required String nameEn,
    required int tagId,
    required String units,
    int? suggestedShelfLifeDays,
    String? imageUrl,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('É necessário iniciar sessão para criar ingredientes personalizados.');
    }
    final uid = user.uid;
    try {
      await user.getIdToken(true);
    } catch (_) {
      // Continua: o write pode ainda assim funcionar com token em cache.
    }

    if (hasIngredientNameConflict(
      namePt: namePt,
      nameEn: nameEn,
      catalog: fullCatalog,
    )) {
      throw StateError(
        'Já existe um ingrediente (catálogo ou teu) com este nome em PT ou EN.',
      );
    }

    final u = units.trim();
    if (u.isEmpty) throw StateError('Indica uma unidade (ex.: g, ml, un).');

    try {
      await _col(uid).add(<String, dynamic>{
      'name_pt': namePt.trim(),
      'name_en': nameEn.trim(),
      'tag_id': tagId,
      'units': u,
      ...?(suggestedShelfLifeDays != null
          ? {'suggestedShelfLifeDays': suggestedShelfLifeDays}
          : null),
      ...?((imageUrl?.trim().isNotEmpty == true)
          ? {'image': imageUrl!.trim()}
          : null),
      'source': 'custom',
      'createdAt': FieldValue.serverTimestamp(),
    });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw StateError(
          'Permissão negada no Firestore. Confirma que iniciaste sessão com a conta '
          'certa e publica as regras no projeto: firebase deploy --only firestore:rules',
        );
      }
      rethrow;
    }
  }
}
