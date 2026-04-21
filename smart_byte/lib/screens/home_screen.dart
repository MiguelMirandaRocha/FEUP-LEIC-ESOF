import 'package:flutter/material.dart';
import '../components/barCodeScanner.dart';
import '../services/ingredient_types_service.dart';

class HomeBody extends StatelessWidget {
  const HomeBody({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BarCode(ingredientTypesService: IngredientTypesService()),
          const Divider(thickness: 2, height: 2),
          const _TodaysMealsSection(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _TodaysMealsSection extends StatelessWidget {
  const _TodaysMealsSection();

  static String _weekdayName(int w) {
    const d = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return d[w - 1];
  }

  static String _monthName(int m) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[m - 1];
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateStr = '${_weekdayName(now.weekday)}, ${_monthName(now.month)} ${now.day}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Today's Meals",
                      style: Theme.of(context).textTheme.titleLarge),
                  Text(dateStr,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                          )),
                ],
              ),
              IconButton(
                onPressed: () {}, // TODO: Step 2 - open add meal dialog
                icon: const Icon(Icons.add_circle_outline),
                iconSize: 32,
                tooltip: 'Add meal',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Column(
                children: [
                  Icon(Icons.restaurant_menu,
                      size: 48, color: Colors.grey.shade300),
                  const SizedBox(height: 8),
                  Text(
                    'No meals planned for today.',
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
