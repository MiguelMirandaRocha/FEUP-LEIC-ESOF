import '../models/ingredient_type.dart';

/// Uses catalog field from Firestore / CSV (`suggestedShelfLifeDays`).
int? suggestExpiryDaysForIngredientType(IngredientType? type) =>
    type?.suggestedShelfLifeDays;
