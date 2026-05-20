import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a recipe scheduled for a specific meal slot on a given date.
///
/// Firestore path: `users/{userId}/scheduled_meals/{docId}`
class ScheduledMeal {
  const ScheduledMeal({
    required this.id,
    required this.recipeId,
    required this.scheduledDate,
    required this.mealType,
    this.isDone = false,
    this.createdAt,
  });

  /// Firestore document ID.
  final String id;

  /// Foreign key to `recipes/{recipeId}` or `users/{uid}/custom_recipes/{recipeId}`.
  final String recipeId;

  /// Date string in `yyyy-MM-dd` format for easy range queries.
  final String scheduledDate;

  /// One of: `Breakfast`, `Lunch`, `Afternoon Snack`, `Dinner`.
  final String mealType;

  /// Whether the user has marked this meal as "done" (ingredients subtracted).
  final bool isDone;

  final DateTime? createdAt;

  /// All supported meal types in display order.
  static const List<String> mealTypes = [
    'Breakfast',
    'Lunch',
    'Afternoon Snack',
    'Dinner',
  ];

  factory ScheduledMeal.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? const <String, dynamic>{};
    final ts = d['createdAt'];
    DateTime? created;
    if (ts is Timestamp) {
      created = ts.toDate();
    } else if (ts is String) {
      created = DateTime.tryParse(ts);
    }

    return ScheduledMeal(
      id: doc.id,
      recipeId: (d['recipeId'] as String?) ?? '',
      scheduledDate: (d['scheduledDate'] as String?) ?? '',
      mealType: (d['mealType'] as String?) ?? '',
      isDone: (d['isDone'] as bool?) ?? false,
      createdAt: created,
    );
  }

  Map<String, dynamic> toFirestore() => <String, dynamic>{
        'recipeId': recipeId,
        'scheduledDate': scheduledDate,
        'mealType': mealType,
        'isDone': isDone,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
