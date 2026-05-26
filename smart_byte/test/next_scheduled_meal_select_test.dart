import 'package:flutter_test/flutter_test.dart';
import 'package:smart_byte/models/scheduled_meal.dart';
import 'package:smart_byte/services/scheduled_meals_service.dart';
import 'package:smart_byte/widgets/next_scheduled_meal_home_card.dart';

void main() {
  group('selectNextUpcomingMeal', () {
    test('after dinner window, prefers next day breakfast over today dinner', () {
      final today = DateTime(2026, 5, 26, 22, 0);
      final todayStr = ScheduledMealsService.dateToString(
        DateTime(today.year, today.month, today.day),
      );
      final tomorrow = DateTime(today.year, today.month, today.day)
          .add(const Duration(days: 1));
      final tomorrowStr = ScheduledMealsService.dateToString(tomorrow);

      final meals = [
        ScheduledMeal(
          id: '1',
          recipeId: 'r1',
          scheduledDate: todayStr,
          mealType: 'Dinner',
          isDone: false,
        ),
        ScheduledMeal(
          id: '2',
          recipeId: 'r1',
          scheduledDate: tomorrowStr,
          mealType: 'Breakfast',
          isDone: false,
        ),
      ];

      final next = selectNextUpcomingMeal(meals, today);
      expect(next?.mealType, 'Breakfast');
      expect(next?.scheduledDate, tomorrowStr);
    });

    test('skips meals marked done', () {
      final today = DateTime(2026, 5, 26, 8, 0);
      final todayStr = ScheduledMealsService.dateToString(
        DateTime(today.year, today.month, today.day),
      );
      final meals = [
        ScheduledMeal(
          id: '1',
          recipeId: 'r1',
          scheduledDate: todayStr,
          mealType: 'Breakfast',
          isDone: true,
        ),
        ScheduledMeal(
          id: '2',
          recipeId: 'r2',
          scheduledDate: todayStr,
          mealType: 'Lunch',
          isDone: false,
        ),
      ];

      final next = selectNextUpcomingMeal(meals, today);
      expect(next?.mealType, 'Lunch');
    });

    test('returns null when nothing upcoming', () {
      final today = DateTime(2026, 5, 26, 22, 0);
      final todayStr = ScheduledMealsService.dateToString(
        DateTime(today.year, today.month, today.day),
      );
      final meals = [
        ScheduledMeal(
          id: '1',
          recipeId: 'r1',
          scheduledDate: todayStr,
          mealType: 'Dinner',
          isDone: false,
        ),
      ];

      expect(selectNextUpcomingMeal(meals, today), isNull);
    });
  });
}
