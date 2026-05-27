import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Manages per-user recipe ratings stored in Firestore.
///
/// Collection path: `users/{uid}/ratings/{idSource}_{recipeId}`
///
/// The composite document ID (`idSource_recipeId`) prevents collisions between
/// the global `recipes` collection and the user-owned `custom_recipes`
/// sub-collection, both of which can have overlapping auto-generated IDs.
class UserRatingsService {
  UserRatingsService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  bool get isSignedIn => _auth.currentUser != null;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('Must be signed in to manage ratings.');
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _firestore.collection('users').doc(uid).collection('ratings');

  String _docId(String recipeId, String idSource) => '${idSource}_$recipeId';

  // ── Read ────────────────────────────────────────────────────────────────────

  /// Streams the current rating (1–5) for one recipe, or `null` if unrated.
  ///
  /// Returns an empty stream (no events) when the user is not signed in,
  /// so widgets can render safely before auth state settles without throwing.
  Stream<int?> watchRating({
    required String recipeId,
    required String idSource,
  }) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    return _col(uid)
        .doc(_docId(recipeId, idSource))
        .snapshots()
        .map((snap) => (snap.data()?['rating'] as num?)?.toInt());
  }

  /// Streams all ratings for the signed-in user as a map keyed by Firestore
  /// document id (`{idSource}_{recipeId}`) with values in the range 1–5.
  ///
  /// Emits an empty map when the user is not signed in.
  Stream<Map<String, int>> watchAllRatings() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const <String, int>{});
    return _col(uid).snapshots().map((snap) {
      final out = <String, int>{};
      for (final doc in snap.docs) {
        final raw = doc.data()['rating'];
        final n = raw is num ? raw.toInt() : int.tryParse('$raw');
        if (n != null && n >= 1 && n <= 5) {
          out[doc.id] = n;
        }
      }
      return Map<String, int>.unmodifiable(out);
    });
  }

  // ── Write ───────────────────────────────────────────────────────────────────

  /// Saves or overwrites a rating.
  ///
  /// Throws [ArgumentError] if [rating] is outside the range 1–5.
  /// Throws [StateError] if the user is not signed in.
  Future<void> setRating({
    required String recipeId,
    required String idSource,
    required int rating,
  }) async {
    if (rating < 1 || rating > 5) {
      throw ArgumentError.value(rating, 'rating', 'Must be between 1 and 5.');
    }
    final uid = _uid;
    await _col(uid).doc(_docId(recipeId, idSource)).set(
      {
        'recipeId': recipeId,
        'idSource': idSource,
        'rating': rating,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Deletes the rating document, effectively resetting the rating to 0.
  ///
  /// Is a no-op if the document does not exist.
  /// Throws [StateError] if the user is not signed in.
  Future<void> deleteRating({
    required String recipeId,
    required String idSource,
  }) async {
    final uid = _uid;
    await _col(uid).doc(_docId(recipeId, idSource)).delete();
  }
}
