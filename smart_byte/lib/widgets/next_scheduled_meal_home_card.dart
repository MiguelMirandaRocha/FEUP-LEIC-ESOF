import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../models/scheduled_meal.dart';
import '../services/recipes_service.dart';
import '../services/scheduled_meals_service.dart';
import '../theme/app_theme.dart';

/// Rough slot index after local wall-clock time (meal model has no clock time).
int _minMealSlotIndexAfterNow(DateTime now) {
  final h = now.hour;
  if (h < 4) return 0;
  if (h < 11) return 0;
  if (h < 14) return 1;
  if (h < 17) return 2;
  if (h < 21) return 3;
  return ScheduledMeal.mealTypes.length;
}

String mealTypeLabelPt(String mealType) {
  switch (mealType) {
    case 'Breakfast':
      return 'Pequeno-almoço';
    case 'Lunch':
      return 'Almoço';
    case 'Afternoon Snack':
      return 'Lanche';
    case 'Dinner':
      return 'Jantar';
    default:
      return mealType;
  }
}

/// Picks the chronologically next unfinished meal from [meals] (already filtered
/// by Firestore `scheduledDate >= today` and typically `!isDone`).
ScheduledMeal? selectNextUpcomingMeal(List<ScheduledMeal> meals, DateTime now) {
  final todayStr = ScheduledMealsService.dateToString(
    DateTime(now.year, now.month, now.day),
  );
  final minIdxToday = _minMealSlotIndexAfterNow(now);

  final sorted = meals
      .where((m) => !m.isDone)
      .toList()
    ..sort((a, b) {
        final ca = a.scheduledDate.compareTo(b.scheduledDate);
        if (ca != 0) return ca;
        return ScheduledMeal.mealTypes
            .indexOf(a.mealType)
            .compareTo(ScheduledMeal.mealTypes.indexOf(b.mealType));
      });

  for (final m in sorted) {
    if (m.scheduledDate.isEmpty || m.recipeId.isEmpty) continue;
    final typeIdx = ScheduledMeal.mealTypes.indexOf(m.mealType);
    if (typeIdx < 0) continue;
    if (m.scheduledDate.compareTo(todayStr) < 0) continue;
    if (m.scheduledDate == todayStr && typeIdx < minIdxToday) continue;
    return m;
  }
  return null;
}

String _describeScheduleDayPt(String ymd, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));
  if (ymd == ScheduledMealsService.dateToString(today)) return 'Hoje';
  if (ymd == ScheduledMealsService.dateToString(tomorrow)) return 'Amanhã';

  final parts = ymd.split('-');
  if (parts.length != 3) return ymd;
  final y = int.tryParse(parts[0]);
  final mo = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || mo == null || d == null) return ymd;
  const months = <String>[
    'jan.',
    'fev.',
    'mar.',
    'abr.',
    'mai.',
    'jun.',
    'jul.',
    'ago.',
    'set.',
    'out.',
    'nov.',
    'dez.',
  ];
  if (mo < 1 || mo > 12) return ymd;
  return '$d ${months[mo - 1]} $y';
}

/// Home / scanner tab: summary of the next planned calendar meal.
class NextScheduledMealHomeCard extends StatelessWidget {
  const NextScheduledMealHomeCard({
    super.key,
    this.mealsService,
    this.recipesService,
    this.firebaseAuth,
    this.onOpenCalendar,
  });

  final ScheduledMealsService? mealsService;
  final RecipesService? recipesService;
  final FirebaseAuth? firebaseAuth;
  final VoidCallback? onOpenCalendar;

  @override
  Widget build(BuildContext context) {
    final auth = firebaseAuth ?? FirebaseAuth.instance;
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      return const SizedBox.shrink();
    }

    final mealsSvc = mealsService ?? ScheduledMealsService();
    final recipesSvc = recipesService ?? RecipesService();

    return StreamBuilder<List<ScheduledMeal>>(
      stream: mealsSvc.watchMealsFromDate(DateTime.now()),
      builder: (context, mealSnap) {
        if (mealSnap.hasError) {
          return _NextMealCardFrame(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Não foi possível carregar o calendário.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                ),
                if (onOpenCalendar != null) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: onOpenCalendar,
                    child: const Text('Abrir calendário'),
                  ),
                ],
              ],
            ),
          );
        }

        if (mealSnap.connectionState == ConnectionState.waiting &&
            !mealSnap.hasData) {
          return const _NextMealCardFrame(
            child: SizedBox(
              height: 28,
              child: Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          );
        }

        final meals = mealSnap.data ?? const <ScheduledMeal>[];
        return StreamBuilder<List<Recipe>>(
          stream: recipesSvc.watchRecipes(userId: uid),
          builder: (context, recipeSnap) {
            if (recipeSnap.hasError) {
              return _NextMealCardFrame(
                child: Text(
                  'Erro ao carregar receitas.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                ),
              );
            }

            final recipes = recipeSnap.data ?? const <Recipe>[];
            final byId = {for (final r in recipes) r.id: r};
            final now = DateTime.now();
            final next = selectNextUpcomingMeal(meals, now);

            if (next == null) {
              return _NextMealCardFrame(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sem refeições planeadas.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Agenda uma receita no calendário.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    if (onOpenCalendar != null) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: onOpenCalendar,
                          icon: const Icon(Icons.calendar_month_outlined, size: 18),
                          label: const Text('Ir para o calendário'),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }

            final recipe = byId[next.recipeId];
            final title = (recipe?.title.trim().isNotEmpty ?? false)
                ? recipe!.title.trim()
                : 'Receita';

            final dayLine = _describeScheduleDayPt(next.scheduledDate, now);
            final slotLine = mealTypeLabelPt(next.mealType);

            return Material(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadii.lg),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadii.lg),
                onTap: onOpenCalendar,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.restaurant_menu_outlined,
                        color: Theme.of(context).colorScheme.primary,
                        size: 26,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Próxima refeição',
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              title,
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '$dayLine · $slotLine',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      if (onOpenCalendar != null)
                        Icon(
                          Icons.chevron_right,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _NextMealCardFrame extends StatelessWidget {
  const _NextMealCardFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: child,
    );
  }
}
