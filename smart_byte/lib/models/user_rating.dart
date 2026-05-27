/// Represents a single user rating for a recipe.
///
/// Stored in Firestore at: `users/{uid}/ratings/{idSource}_{recipeId}`
class UserRating {
  const UserRating({
    required this.recipeId,
    required this.idSource,
    required this.rating,
  });

  final String recipeId;

  /// Source collection of the recipe: `'global'` or `'custom'`.
  ///
  /// Global recipes come from the top-level `recipes` collection; custom
  /// recipes come from `users/{uid}/custom_recipes`.  Including this in the
  /// document ID prevents ID collisions between the two collections.
  final String idSource;

  /// Star rating, integer in the range 1–5.
  final int rating;

  /// Deterministic Firestore document ID that is unique per (user, recipe).
  String get docId => '${idSource}_$recipeId';

  factory UserRating.fromFirestore(Map<String, dynamic> data) {
    return UserRating(
      recipeId: data['recipeId'] as String,
      idSource: data['idSource'] as String,
      rating: (data['rating'] as num).toInt(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'recipeId': recipeId,
        'idSource': idSource,
        'rating': rating,
      };
}
