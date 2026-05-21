import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../models/scheduled_meal.dart';
import '../services/recipes_service.dart';
import '../services/scheduled_meals_service.dart';
import '../services/user_foods_service.dart';
import '../widgets/recipe_card.dart';
import 'recipe_details_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  CalendarBody – top-level widget for the Calendar tab
// ─────────────────────────────────────────────────────────────────────────────

class CalendarBody extends StatefulWidget {
  const CalendarBody({super.key});

  @override
  State<CalendarBody> createState() => _CalendarBodyState();
}

class _CalendarBodyState extends State<CalendarBody> {
  final ScheduledMealsService _mealsService = ScheduledMealsService();
  final UserFoodsService _foodsService = UserFoodsService();
  final RecipesService _recipesService = RecipesService();

  DateTime _focusedDay = DateTime.now();
  late DateTime _selectedDay;

  // Cached data for the visible month.
  List<ScheduledMeal> _monthMeals = [];
  List<_PantryDoc> _allPantryDocs = [];
  Map<String, Recipe> _recipesById = {};

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDay = DateTime(now.year, now.month, now.day);
  }

  // ── Data helpers ─────────────────────────────────────────────────────────

  /// Dates in current month that have ≥1 scheduled meal.
  Set<String> get _mealDates =>
      _monthMeals.map((m) => m.scheduledDate).toSet();

  /// Map of 'yyyy-MM-dd' → list of expiring pantry items.
  Map<String, List<_PantryDoc>> get _expiryByDate {
    final map = <String, List<_PantryDoc>>{};
    for (final doc in _allPantryDocs) {
      final expiry = doc.expiryDate;
      if (expiry == null) continue;
      final key = ScheduledMealsService.dateToString(expiry);
      (map[key] ??= []).add(doc);
    }
    return map;
  }

  List<ScheduledMeal> _mealsForDay(DateTime day) {
    final key = ScheduledMealsService.dateToString(day);
    return _monthMeals.where((m) => m.scheduledDate == key).toList();
  }

  List<_PantryDoc> _expiringForDay(DateTime day) {
    final key = ScheduledMealsService.dateToString(day);
    return _expiryByDate[key] ?? [];
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Center(child: Text('Please sign in.'));
    }

    // Stream 1: scheduled meals for the focused month.
    return StreamBuilder<List<ScheduledMeal>>(
      stream: _mealsService.watchMealsForMonth(
          _focusedDay.year, _focusedDay.month),
      builder: (context, mealSnap) {
        if (mealSnap.hasData) _monthMeals = mealSnap.data!;

        // Stream 2: all pantry items (for expiry dots).
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _foodsService.watchFoods(),
          builder: (context, pantrySnap) {
            if (pantrySnap.hasData) {
              _allPantryDocs = pantrySnap.data!.docs
                  .map((d) => _PantryDoc.fromDoc(d))
                  .toList();
            }

            // Stream 3: recipe catalog (to resolve recipe titles/images).
            return StreamBuilder<List<Recipe>>(
              stream: _recipesService.watchRecipes(userId: uid),
              builder: (context, recipeSnap) {
                if (recipeSnap.hasData) {
                  _recipesById = {
                    for (final r in recipeSnap.data!) r.id: r,
                  };
                }

                return _buildContent(context);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildContent(BuildContext context) {
    final dayMeals = _mealsForDay(_selectedDay);
    final dayExpiring = _expiringForDay(_selectedDay);
    final expiryDates = _expiryByDate;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Calendar ────────────────────────────────────────────────────
          TableCalendar<String>(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: CalendarFormat.month,
            availableCalendarFormats: const {CalendarFormat.month: 'Month'},
            startingDayOfWeek: StartingDayOfWeek.sunday,
            selectedDayPredicate: (d) => isSameDay(_selectedDay, d),
            onDaySelected: (sel, focused) {
              setState(() {
                _selectedDay = sel;
                _focusedDay = focused;
              });
            },
            onPageChanged: (focused) {
              setState(() => _focusedDay = focused);
            },
            eventLoader: (_) => [], // dots handled via markerBuilder
            calendarBuilders: CalendarBuilders(
              markerBuilder: (ctx, day, _) {
                final key = ScheduledMealsService.dateToString(day);
                final hasMeal = _mealDates.contains(key);
                final hasExpiry = expiryDates.containsKey(key);
                if (!hasMeal && !hasExpiry) return null;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (hasMeal) _dot(Colors.blue),
                    if (hasMeal && hasExpiry) const SizedBox(width: 2),
                    if (hasExpiry) _dot(Colors.red),
                  ],
                );
              },
            ),
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color:
                    Theme.of(context).colorScheme.primary.withOpacity(0.4),
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
              outsideDaysVisible: false,
            ),
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),
          ),

          const SizedBox(height: 8),

          // ── Day Detail Panel ────────────────────────────────────────────
          _DayDetailPanel(
            day: _selectedDay,
            meals: dayMeals,
            expiringItems: dayExpiring,
            recipesById: _recipesById,
            mealsService: _mealsService,
            recipesService: _recipesService,
            onChanged: () => setState(() {}),
          ),
        ],
      ),
    );
  }

  Widget _dot(Color color) => Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Lightweight wrapper for a pantry doc (just what we need here)
// ─────────────────────────────────────────────────────────────────────────────

class _PantryDoc {
  final String name;
  final DateTime? expiryDate;

  const _PantryDoc({required this.name, this.expiryDate});

  static _PantryDoc fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    final ing = Ingredient.fromMap(d);
    final raw = d['expiryDate'] as String?;
    DateTime? expiry;
    if (raw != null) {
      final parts = raw.trim().split('/');
      if (parts.length == 3) {
        final day = int.tryParse(parts[0]);
        final mon = int.tryParse(parts[1]);
        final yr = int.tryParse(parts[2]);
        if (day != null && mon != null && yr != null) {
          expiry = DateTime(yr, mon, day);
        }
      }
      expiry ??= DateTime.tryParse(raw.trim());
    }
    return _PantryDoc(name: ing.name, expiryDate: expiry);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Day Detail Panel
// ─────────────────────────────────────────────────────────────────────────────

class _DayDetailPanel extends StatelessWidget {
  const _DayDetailPanel({
    required this.day,
    required this.meals,
    required this.expiringItems,
    required this.recipesById,
    required this.mealsService,
    required this.recipesService,
    required this.onChanged,
  });

  final DateTime day;
  final List<ScheduledMeal> meals;
  final List<_PantryDoc> expiringItems;
  final Map<String, Recipe> recipesById;
  final ScheduledMealsService mealsService;
  final RecipesService recipesService;
  final VoidCallback onChanged;

  static const _mealTypes = ScheduledMeal.mealTypes;
  static const _mealColors = [
    Color(0xFFF9D0CC), // Breakfast
    Color(0xFFB8D8D8), // Lunch
    Color(0xFFFFE4B5), // Afternoon Snack
    Color(0xFFB0C4DE), // Dinner
  ];

  String _formatDate(DateTime d) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  ScheduledMeal? _mealFor(String type) {
    for (final m in meals) {
      if (m.mealType == type) return m;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isEmpty = meals.isEmpty && expiringItems.isEmpty;

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.outlineVariant.withOpacity(0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              _formatDate(day),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            if (isEmpty)
              _emptyState(context)
            else ...[
              // ── Meal Grid ──────────────────────────────────────────────
              const Text('Meals',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 8),
              _buildMealGrid(context),

              // ── Expiring Ingredients ───────────────────────────────────
              if (expiringItems.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Text('Expiring Ingredients',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 8),
                ...expiringItems.map((item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber_rounded,
                              size: 16, color: Colors.red.shade400),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(item.name,
                                style: const TextStyle(fontSize: 13)),
                          ),
                        ],
                      ),
                    )),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Icon(Icons.event_available,
                size: 48,
                color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.4)),
            const SizedBox(height: 12),
            Text(
              'Nothing planned or expiring',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            _scheduleButton(context, null),
          ],
        ),
      ),
    );
  }

  Widget _buildMealGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 0.72,
      children: List.generate(_mealTypes.length, (i) {
        final type = _mealTypes[i];
        final meal = _mealFor(type);
        final recipe = meal != null ? recipesById[meal.recipeId] : null;
        return _MealSlot(
          mealType: type,
          color: _mealColors[i],
          meal: meal,
          recipe: recipe,
          day: day,
          mealsService: mealsService,
          recipesService: recipesService,
          recipesById: recipesById,
          onChanged: onChanged,
        );
      }),
    );
  }

  Widget _scheduleButton(BuildContext context, String? mealType) {
    return FilledButton.tonalIcon(
      onPressed: () => _openRecipePicker(context, mealType),
      icon: const Icon(Icons.add, size: 18),
      label: const Text('Schedule Recipe'),
    );
  }

  void _openRecipePicker(BuildContext context, String? mealType) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _RecipePickerSheet(
        day: day,
        initialMealType: mealType,
        mealsService: mealsService,
        recipesService: recipesService,
        onScheduled: onChanged,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Single Meal Slot (one of the 4 cells in the 2×2 grid)
// ─────────────────────────────────────────────────────────────────────────────

class _MealSlot extends StatelessWidget {
  const _MealSlot({
    required this.mealType,
    required this.color,
    required this.meal,
    required this.recipe,
    required this.day,
    required this.mealsService,
    required this.recipesService,
    required this.recipesById,
    required this.onChanged,
  });

  final String mealType;
  final Color color;
  final ScheduledMeal? meal;
  final Recipe? recipe;
  final DateTime day;
  final ScheduledMealsService mealsService;
  final RecipesService recipesService;
  final Map<String, Recipe> recipesById;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      elevation: meal != null && recipe != null ? 2 : 0,
      shadowColor: color.withValues(alpha: 0.4),
      child: meal != null && recipe != null
          ? _filledSlot(context)
          : _emptySlot(context),
    );
  }

  // ── Filled slot ────────────────────────────────────────────────────────

  Widget _filledSlot(BuildContext context) {
    final r = recipe!;
    final m = meal!;
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => RecipeDetailsScreen(recipe: r)),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background image
          _recipeImage(r, cs),

          // Gradient overlay for legibility
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.0),
                  Colors.black.withValues(alpha: 0.15),
                  Colors.black.withValues(alpha: 0.65),
                ],
                stops: const [0.15, 0.45, 1.0],
              ),
            ),
          ),

          // Meal type pill (top-left)
          Positioned(
            left: 6,
            top: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                mealType,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),

          // Done badge (top-right)
          if (m.isDone)
            Positioned(
              right: 6,
              top: 6,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, size: 12, color: Colors.white),
              ),
            ),

          // Bottom content: title + actions
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Recipe title
                  Text(
                    r.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.2,
                      shadows: [
                        Shadow(blurRadius: 4, color: Colors.black54),
                      ],
                    ),
                  ),
                  const SizedBox(height: 5),
                  // Action buttons row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Done / Cooked button
                      _SlotActionButton(
                        icon: m.isDone
                            ? Icons.check_circle
                            : Icons.check_circle_outline,
                        label: m.isDone ? 'Cooked' : 'Done',
                        color: m.isDone
                            ? Colors.green.shade300
                            : Colors.white70,
                        onTap: m.isDone
                            ? null
                            : () => _markDone(context, m, r),
                      ),
                      const SizedBox(width: 6),
                      // Remove button
                      _SlotActionButton(
                        icon: Icons.delete_outline,
                        label: 'Remove',
                        color: Colors.red.shade200,
                        onTap: () async {
                          await mealsService.unscheduleMeal(m.id);
                          onChanged();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _markDone(
      BuildContext context, ScheduledMeal m, Recipe r) async {
    // Use the Recipe model's convenience getter for ingredient type IDs.
    final ids = r.ingredientTypeIds;
    final removed =
        await mealsService.subtractPantryIngredients(ingredientTypeIds: ids);
    await mealsService.markMealDone(m.id);
    onChanged();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Marked as done — $removed pantry item(s) used.'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  // ── Empty slot ─────────────────────────────────────────────────────────

  Widget _emptySlot(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => _RecipePickerSheet(
            day: day,
            initialMealType: mealType,
            mealsService: mealsService,
            recipesService: recipesService,
            onScheduled: onChanged,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withValues(alpha: 0.35),
            width: 1.5,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Meal label
            Text(
              mealType,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: cs.onSurfaceVariant.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 8),
            // Add icon circle
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.18),
                border: Border.all(
                  color: color.withValues(alpha: 0.45),
                  width: 1.5,
                ),
              ),
              child: Icon(
                Icons.add_rounded,
                size: 22,
                color: cs.onSurfaceVariant.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Add recipe',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: cs.onSurfaceVariant.withValues(alpha: 0.45),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Image helpers ──────────────────────────────────────────────────────

  Widget _recipeImage(Recipe r, ColorScheme cs) {
    if (r.image != null && r.image!.startsWith('http')) {
      return Image.network(
        r.image!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, e, s) => _placeholder(cs),
      );
    }
    return _placeholder(cs);
  }

  Widget _placeholder(ColorScheme cs) => Container(
        color: cs.surfaceContainerHighest,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.restaurant_menu, size: 32, color: cs.onSurfaceVariant.withValues(alpha: 0.3)),
            const SizedBox(height: 4),
            Text(
              mealType,
              style: TextStyle(
                fontSize: 10,
                color: cs.onSurfaceVariant.withValues(alpha: 0.3),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
}

/// Small pill-style action button used inside filled meal slots.
class _SlotActionButton extends StatelessWidget {
  const _SlotActionButton({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Recipe Picker Bottom Sheet
// ─────────────────────────────────────────────────────────────────────────────

class _RecipePickerSheet extends StatefulWidget {
  const _RecipePickerSheet({
    required this.day,
    required this.initialMealType,
    required this.mealsService,
    required this.recipesService,
    required this.onScheduled,
  });

  final DateTime day;
  final String? initialMealType;
  final ScheduledMealsService mealsService;
  final RecipesService recipesService;
  final VoidCallback onScheduled;

  @override
  State<_RecipePickerSheet> createState() => _RecipePickerSheetState();
}

class _RecipePickerSheetState extends State<_RecipePickerSheet> {
  late String _selectedMealType;
  final _searchController = TextEditingController();
  String _query = '';
  List<Recipe> _allRecipes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _selectedMealType =
        widget.initialMealType ?? ScheduledMeal.mealTypes.first;
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    try {
      final list = await widget.recipesService.fetchRecipes();
      if (mounted) setState(() { _allRecipes = list; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Recipe> get _filtered {
    if (_query.isEmpty) return _allRecipes;
    final q = _query.toLowerCase();
    return _allRecipes
        .where((r) =>
            r.title.toLowerCase().contains(q) ||
            r.description.toLowerCase().contains(q))
        .toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Schedule Recipe',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ScheduledMealsService.dateToString(widget.day),
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),

            // Meal type selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ScheduledMeal.mealTypes.map((type) {
                    final selected = type == _selectedMealType;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(type),
                        selected: selected,
                        onSelected: (_) =>
                            setState(() => _selectedMealType = type),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search recipes...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none),
                  filled: true,
                  fillColor: cs.surfaceContainerHighest.withOpacity(0.5),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                ),
                onChanged: (v) => setState(() => _query = v.trim()),
              ),
            ),
            const SizedBox(height: 12),

            // Recipe grid
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _filtered.isEmpty
                      ? Center(
                          child: Text('No recipes found.',
                              style:
                                  TextStyle(color: cs.onSurfaceVariant)))
                      : GridView.builder(
                          controller: scrollController,
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.78,
                          ),
                          itemCount: _filtered.length,
                          itemBuilder: (context, i) {
                            final recipe = _filtered[i];
                            return RecipeCard(
                              recipe: recipe,
                              onTap: () => _schedule(recipe),
                            );
                          },
                        ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _schedule(Recipe recipe) async {
    await widget.mealsService.scheduleMeal(
      recipeId: recipe.id,
      date: widget.day,
      mealType: _selectedMealType,
    );
    widget.onScheduled();
    if (mounted) Navigator.of(context).pop();
  }
}
