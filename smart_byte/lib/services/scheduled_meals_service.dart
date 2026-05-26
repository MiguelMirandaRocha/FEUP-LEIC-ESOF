import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/scheduled_meal.dart';

/// CRUD service for scheduled meals.
///
/// Firestore path: `users/{userId}/scheduled_meals/{docId}`
///
/// Each document stores a single recipe scheduled for a meal type on a date.
/// The `scheduledDate` field is a `yyyy-MM-dd` string so we can do efficient
/// range queries for a whole month.
class ScheduledMealsService {
  ScheduledMealsService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String get _uid => _auth.currentUser?.uid ?? 'local_user';

  CollectionReference<Map<String, dynamic>> _col(String userId) =>
      _firestore.collection('users').doc(userId).collection('scheduled_meals');

  // ── Helpers ──────────────────────────────────────────────────────────────

  /// Format a [DateTime] as `yyyy-MM-dd`.
  static String dateToString(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  // ── Write ────────────────────────────────────────────────────────────────

  /// Schedule a recipe for a given date and meal slot.
  Future<void> scheduleMeal({
    required String recipeId,
    required DateTime date,
    required String mealType,
  }) async {
    final dateStr = dateToString(date);

    // Prevent duplicate scheduling for the same slot.
    final existing = await _col(_uid)
        .where('scheduledDate', isEqualTo: dateStr)
        .where('mealType', isEqualTo: mealType)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      // Update existing slot instead of creating a duplicate.
      await existing.docs.first.reference.update({
        'recipeId': recipeId,
        'isDone': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return;
    }

    final meal = ScheduledMeal(
      id: '',
      recipeId: recipeId,
      scheduledDate: dateStr,
      mealType: mealType,
    );
    await _col(_uid).add(meal.toFirestore());
  }

  /// Remove a scheduled meal by its document ID.
  Future<void> unscheduleMeal(String docId) async {
    await _col(_uid).doc(docId).delete();
  }

  /// Mark a meal as done (user cooked it — pantry subtraction handled by caller).
  Future<void> markMealDone(String docId) async {
    await _col(_uid).doc(docId).update({'isDone': true});
  }

  /// Undo a "done" marking.
  Future<void> markMealUndone(String docId) async {
    await _col(_uid).doc(docId).update({'isDone': false});
  }

  // ── Read ─────────────────────────────────────────────────────────────────

  /// Real-time stream of all scheduled meals for the given month.
  ///
  /// Used by the calendar widget to render dot indicators.
  Stream<List<ScheduledMeal>> watchMealsForMonth(int year, int month) {
    final start = dateToString(DateTime(year, month, 1));
    final end = dateToString(DateTime(year, month + 1, 0)); // last day

    return _col(_uid)
        .where('scheduledDate', isGreaterThanOrEqualTo: start)
        .where('scheduledDate', isLessThanOrEqualTo: end)
        .snapshots()
        .map((snap) => snap.docs
            .map(ScheduledMeal.fromFirestore)
            .toList(growable: false));
  }

  /// One-shot fetch of all meals for a specific date.
  Future<List<ScheduledMeal>> fetchMealsForDate(DateTime date) async {
    final dateStr = dateToString(date);
    final snap = await _col(_uid)
        .where('scheduledDate', isEqualTo: dateStr)
        .get();
    return snap.docs
        .map(ScheduledMeal.fromFirestore)
        .toList(growable: false);
  }

  /// Real-time stream of meals on or after [minDate] (local calendar day).
  ///
  /// [isDone] is filtered client-side to avoid extra Firestore composite indexes.
  /// Callers should sort and pick the next slot they care about.
  Stream<List<ScheduledMeal>> watchMealsFromDate(DateTime minDate) {
    final start = dateToString(
      DateTime(minDate.year, minDate.month, minDate.day),
    );
    return _col(_uid)
        .where('scheduledDate', isGreaterThanOrEqualTo: start)
        .snapshots()
        .map((snap) => snap.docs
            .map(ScheduledMeal.fromFirestore)
            .where((m) => !m.isDone)
            .toList(growable: false));
  }

  // ── Pantry subtraction ───────────────────────────────────────────────────

  /// Subtract pantry items matching the recipe's ingredient list.
  ///
  /// For each ingredient in the recipe, we find the *first* pantry doc whose
  /// `ingredientTypeId` matches and delete it (quantity = 1 item per doc in
  /// the current schema).
  ///
  /// Returns the number of items actually removed.
  Future<int> subtractPantryIngredients({
    required List<String> ingredientTypeIds,
  }) async {
    final foodsCol =
        _firestore.collection('users').doc(_uid).collection('foods');

    int removed = 0;
    for (final typeId in ingredientTypeIds) {
      if (typeId.trim().isEmpty) continue;

      final snap = await foodsCol
          .where('ingredientTypeId', isEqualTo: typeId)
          .limit(1)
          .get();

      if (snap.docs.isNotEmpty) {
        await snap.docs.first.reference.delete();
        removed++;
      }
    }
    return removed;
  }
}
