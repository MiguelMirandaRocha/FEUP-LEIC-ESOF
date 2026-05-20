import 'package:flutter/material.dart';

import '../models/ingredient_type.dart';
import '../models/recipe.dart';
import '../services/ingredient_types_service.dart';
import '../services/user_foods_service.dart';
import '../utils/pantry_index.dart';
import '../utils/recipe_recommendation.dart';
import '../widgets/recipe_ingredient_pantry_row.dart';
import 'create_recipe_screen.dart';

class RecipeDetailsScreen extends StatefulWidget {
  const RecipeDetailsScreen({
    super.key,
    required this.recipe,
    this.ingredientCatalogLoader,
    this.pantryStream,
  });

  final Recipe recipe;

  /// Test hook: allows widget tests to bypass [IngredientTypesService] (and
  /// therefore Firebase initialization) by supplying a custom catalog loader.
  /// In production, this is `null` and the default service is used.
  final Future<List<IngredientType>> Function()? ingredientCatalogLoader;

  /// Test hook: override pantry food docs for per-ingredient status.
  /// In production, defaults to [UserFoodsService.watchFoods].
  final Stream<List<Map<String, dynamic>>>? pantryStream;

  @override
  State<RecipeDetailsScreen> createState() => _RecipeDetailsScreenState();
}

class _RecipeDetailsScreenState extends State<RecipeDetailsScreen> {
  late final Future<List<IngredientType>> _catalogFuture;
  late final Stream<List<Map<String, dynamic>>> _pantryStream;
  UserFoodsService? _foodsService;
  UserFoodsService get _foodsSvc => _foodsService ??= UserFoodsService();

  @override
  void initState() {
    super.initState();
    final loader = widget.ingredientCatalogLoader ??
        () => IngredientTypesService().fetchIngredientTypes();
    _catalogFuture = loader();

    final source = widget.pantryStream ??
        _foodsSvc.watchFoods().map(
              (snap) =>
                  snap.docs.map((d) => d.data()).toList(growable: false),
            );
    _pantryStream = source.isBroadcast ? source : source.asBroadcastStream();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;

    return Scaffold(
      appBar: AppBar(
        title: Text(r.title),
        actions: [
          if (r.isCustom)
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit),
              onPressed: () async {
                final updated = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => CreateRecipeScreen(initialRecipe: r),
                  ),
                );
                if (!context.mounted) return;
                if (updated == true) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Receita atualizada.')),
                  );
                }
              },
            ),
        ],
      ),
      body: FutureBuilder<List<IngredientType>>(
        future: _catalogFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Erro ao carregar ingredientes.'),
                const SizedBox(height: 12),
                Text('Detalhe: ${snapshot.error}'),
              ],
            );
          }

          final catalog = snapshot.data ?? const <IngredientType>[];
          final byId = <String, IngredientType>{
            for (final t in catalog) t.id: t,
          };

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (r.image != null && r.image!.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: (r.image!.startsWith('http'))
                      ? Image.network(
                          r.image!,
                          height: 180,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            height: 180,
                            color: Colors.grey.shade300,
                            child: const Icon(Icons.fastfood, size: 50),
                          ),
                        )
                      : Image.asset(
                          r.image!,
                          height: 180,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            height: 180,
                            color: Colors.grey.shade300,
                            child: const Icon(Icons.fastfood, size: 50),
                          ),
                        ),
                ),
              if (r.image == null || r.image!.isEmpty) ...[
                Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.fastfood, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 16),
              ] else ...[
                const SizedBox(height: 16),
              ],

              Text(
                r.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),

              Text(
                r.description,
                style: Theme.of(context).textTheme.bodyMedium,
              ),

              const SizedBox(height: 16),

              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  Chip(label: Text('Dificuldade: ${r.difficulty}')),
                  Chip(label: Text('Tempo: ${r.estimatedTime}')),
                  Chip(label: Text('Porções: ${r.portions}')),
                ],
              ),

              const SizedBox(height: 20),

              Text(
                'Ingredientes (ordem de utilização)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),

              if (r.ingredients.isEmpty)
                const Text('Sem ingredientes definidos.')
              else
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: _pantryStream,
                  builder: (context, pantrySnap) {
                    final hasPantryData =
                        pantrySnap.hasData && pantrySnap.data!.isNotEmpty;
                    final pantryIndex = hasPantryData
                        ? buildPantryIndexFromFoodDocs(pantrySnap.data!)
                        : null;
                    final matchScore = pantryIndex != null
                        ? scoreRecipe(r, pantryIndex)
                        : null;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (matchScore != null &&
                            matchScore.totalIngredients > 0) ...[
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              Chip(
                                avatar: const Icon(Icons.inventory_2_outlined,
                                    size: 18),
                                label: Text(
                                  '${matchScore.matchedCount}/${matchScore.totalIngredients} na despensa',
                                ),
                              ),
                              if (matchScore.expiringMatchCount > 0)
                                Chip(
                                  avatar:
                                      const Icon(Icons.schedule, size: 18),
                                  label: Text(
                                    matchScore.expiringMatchCount == 1
                                        ? '1 a expirar'
                                        : '${matchScore.expiringMatchCount} a expirar',
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                        ],
                        for (final ing in r.ingredients)
                          RecipeIngredientPantryRow(
                            displayName: _ingredientName(ing, byId),
                            quantityLine: _formatQty(ing.amount, ing.unit),
                            note: ing.note,
                            inPantry: pantryIndex != null
                                ? pantryIndex.has(ing.ingredientTypeId)
                                : null,
                            daysLeft: pantryIndex
                                ?.entryFor(ing.ingredientTypeId)
                                ?.daysLeft,
                          ),
                      ],
                    );
                  },
                ),

              const SizedBox(height: 20),

              Text(
                'Passo-a-passo',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),

              if (r.steps.isEmpty)
                const Text('Sem passos definidos.')
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < r.steps.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          '${i + 1}. ${r.steps[i]}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }

  String _ingredientName(
    RecipeIngredient ing,
    Map<String, IngredientType> byId,
  ) {
    final id = ing.ingredientTypeId;
    return byId[id]?.displayLabel ?? id;
  }

  String _formatQty(double? amount, String? unit) {
    if (amount == null) return '';
    final a = (amount % 1 == 0) ? amount.toInt().toString() : amount.toString();
    if (unit == null || unit.trim().isEmpty) return '$a ';
    return '$a ${unit.trim()} ';
  }
}

