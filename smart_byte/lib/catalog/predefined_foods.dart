import '../models/predefined_food.dart';

/// Predefined foods catalog (Bring!-style).
///
/// All user foods should reference one of these items to avoid duplicates with different names.
const List<PredefinedFood> kPredefinedFoods = [
  PredefinedFood(key: 'milk', name: 'Leite', tags: ['dairy']),
  PredefinedFood(key: 'yogurt', name: 'Iogurte', tags: ['dairy']),
  PredefinedFood(key: 'cheese', name: 'Queijo', tags: ['dairy']),
  PredefinedFood(key: 'butter', name: 'Manteiga', tags: ['dairy']),
  PredefinedFood(key: 'meat', name: 'Carne', tags: ['meat']),
  PredefinedFood(key: 'fish', name: 'Peixe', tags: ['fish']),
  PredefinedFood(key: 'eggs', name: 'Ovos', tags: ['eggs']),
  PredefinedFood(key: 'bread', name: 'Pão', tags: ['bakery']),
  PredefinedFood(key: 'pasta', name: 'Massa', tags: ['grain']),
  PredefinedFood(key: 'rice', name: 'Arroz', tags: ['grain']),
  PredefinedFood(key: 'cereal', name: 'Cereais', tags: ['grain']),
  PredefinedFood(key: 'fruit', name: 'Fruta', tags: ['fruit']),
  PredefinedFood(key: 'vegetables', name: 'Legumes', tags: ['vegetable']),
  PredefinedFood(key: 'snack', name: 'Snack', tags: ['snack']),
  PredefinedFood(key: 'sweets', name: 'Doces', tags: ['sweet']),
  PredefinedFood(key: 'soup', name: 'Sopa', tags: ['prepared']),
  PredefinedFood(key: 'sauce', name: 'Molho', tags: ['prepared']),
  PredefinedFood(key: 'juice', name: 'Sumo', tags: ['drink']),
  PredefinedFood(key: 'soft_drink', name: 'Refrigerante', tags: ['drink']),
  PredefinedFood(key: 'water', name: 'Água', tags: ['drink']),
  PredefinedFood(key: 'coffee', name: 'Café', tags: ['drink']),
  PredefinedFood(key: 'tea', name: 'Chá', tags: ['drink']),
  PredefinedFood(key: 'oil', name: 'Óleo/Azeite', tags: ['pantry']),
  PredefinedFood(key: 'canned', name: 'Conserva', tags: ['pantry']),
  PredefinedFood(key: 'chocolate', name: 'Chocolate', tags: ['sweet']),
  PredefinedFood(key: 'cookies', name: 'Bolachas', tags: ['snack']),
];

