import 'package:flutter/material.dart';
import 'package:smart_byte/models/macros.dart';

import '../models/ingredient_type.dart';
import '../models/recipe.dart';
import '../services/ingredient_types_service.dart';
import '../services/user_custom_recipes_service.dart';
import '../services/user_foods_service.dart';
import '../services/user_ratings_service.dart';
import '../utils/pantry_index.dart';
import '../utils/recipe_recommendation.dart';
import '../widgets/recipe_ingredient_pantry_row.dart';
import '../widgets/star_rating_widget.dart';
import 'create_recipe_screen.dart';

class RecipeDetailsScreen extends StatefulWidget {
  const RecipeDetailsScreen({
    super.key,
    required this.recipe,
    this.ingredientCatalogLoader,
    this.pantryStream,
    this.ratingsService,
    this.onDeleteCustomRecipe,
  });

  final Recipe recipe;

  /// Test hook: allows widget tests to bypass [IngredientTypesService] (and
  /// therefore Firebase initialization) by supplying a custom catalog loader.
  /// In production, this is `null` and the default service is used.
  final Future<List<IngredientType>> Function()? ingredientCatalogLoader;

  /// Test hook: override pantry food docs for per-ingredient status.
  /// In production, defaults to [UserFoodsService.watchFoods].
  final Stream<List<Map<String, dynamic>>>? pantryStream;

  /// Test hook: supply a fake [UserRatingsService] so widget tests do not need
  /// [Firebase.initializeApp]. When `null`, a real service is created.
  final UserRatingsService? ratingsService;

  /// Test hook: when non-null, invoked instead of [UserCustomRecipesService]
  /// on delete. Production leaves this `null`.
  final Future<void> Function(String recipeId)? onDeleteCustomRecipe;

  @override
  State<RecipeDetailsScreen> createState() => _RecipeDetailsScreenState();
}

class _RecipeDetailsScreenState extends State<RecipeDetailsScreen> {
  late final Future<List<IngredientType>> _catalogFuture;
  bool _showTotal = false;
  late final Stream<List<Map<String, dynamic>>> _pantryStream;
  UserFoodsService? _foodsService;
  UserFoodsService get _foodsSvc => _foodsService ??= UserFoodsService();
  late final UserRatingsService _ratingsService;
  UserCustomRecipesService? _customRecipesService;
  UserCustomRecipesService get _customRecipesSvc =>
      _customRecipesService ??= UserCustomRecipesService();
  bool _deleting = false;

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

    _ratingsService = widget.ratingsService ?? UserRatingsService();
  }

  Future<void> _confirmAndDeleteCustomRecipe(BuildContext context) async {
    final r = widget.recipe;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Apagar receita?'),
        content: Text(
          'A receita "${r.title}" será removida de forma permanente. '
          'Esta ação não pode ser anulada.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _deleting = true);
    try {
      if (widget.onDeleteCustomRecipe != null) {
        await widget.onDeleteCustomRecipe!(r.id);
      } else {
        await _customRecipesSvc.deleteCustomRecipe(r.id);
      }
      if (!mounted) return;
      navigator.pop(true);
      messenger.showSnackBar(
        const SnackBar(content: Text('Receita apagada.')),
      );
    } catch (e) {
      if (!context.mounted) return;
      final cs = Theme.of(context).colorScheme;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Não foi possível apagar: $e',
            style: TextStyle(color: cs.onError),
          ),
          backgroundColor: cs.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;

    return Scaffold(
      appBar: AppBar(
        title: Text(r.title),
        actions: [
          if (r.isCustom) ...[
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit),
              onPressed: _deleting
                  ? null
                  : () async {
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
            IconButton(
              key: const Key('recipe_details_delete'),
              tooltip: 'Apagar',
              onPressed: _deleting ? null : () => _confirmAndDeleteCustomRecipe(context),
              icon: _deleting
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    )
                  : const Icon(Icons.delete_outline),
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<IngredientType>>(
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

              const SizedBox(height: 16),

              Row(
                children: [
                  Text(
                    'A minha avaliação',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(width: 12),
                  StarRatingWidget(
                    recipeId: r.id,
                    idSource: r.isCustom ? 'custom' : 'global',
                    ratingsService: _ratingsService,
                  ),
                ],
              ),

              if (r.macros != null && r.macros!.hasData) ...[
                const SizedBox(height: 20),
                Row(
                  children: [
                    Text(
                      'Informação Nutricional',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const Spacer(),
                    Text(
                      'Por porção',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Switch(
                      value: _showTotal,
                      onChanged: (v) => setState(() => _showTotal = v),
                    ),
                    Text(
                      'Total',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _showTotal
                      ? '${r.portions} porções no total'
                      : 'por porção individual',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                ),
                const SizedBox(height: 8),
                _MacrosTable(
                  macros: _showTotal
                      ? r.macros!.scaled(r.portions)
                      : r.macros!,
                ),
              ] else ...[
                const SizedBox(height: 20),
                Text(
                  'Informação Nutricional',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Nutritional information is currently unavailable for this recipe.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: Theme.of(context).colorScheme.outline,
                      ),
                ),
              ],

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
      ),
    );
  }

  String _ingredientName(
    RecipeIngredient ing,
    Map<String, IngredientType> byId,
  ) {
    final id = ing.ingredientTypeId;
    final t = byId[id];
    final name = t?.displayLabel ?? id;
    final qty = _formatQty(ing.amount, ing.unit);
    final note = (ing.note != null && ing.note!.trim().isNotEmpty)
        ? ' — ${ing.note}'
        : '';
    return '- $qty$name$note';
  }

  String _formatQty(double? amount, String? unit) {
    if (amount == null) return '';
    final a = (amount % 1 == 0) ? amount.toInt().toString() : amount.toString();
    if (unit == null || unit.trim().isEmpty) return '$a ';
    return '$a ${unit.trim()} ';
  }
}

class _MacrosTable extends StatelessWidget {
  const _MacrosTable({required this.macros});

  final RecipeMacros macros;

  @override
  Widget build(BuildContext context) {
    final rows = <({String label, double? value, String unit})>[
      (label: 'Calorias', value: macros.caloriesK, unit: 'kcal'),
      (label: 'Gordura',  value: macros.fatG,      unit: 'g'),
      (label: 'Hidratos', value: macros.carbsG,    unit: 'g'),
      (label: 'Açúcar',   value: macros.sugarG,    unit: 'g'),
      (label: 'Proteína', value: macros.proteinG,  unit: 'g'),
      (label: 'Fibra',    value: macros.fiberG,    unit: 'g'),
      (label: 'Sal',    value: macros.saltMg,    unit: 'mg'),
    ].where((r) => r.value != null).toList();

    return Table(
      border: TableBorder.all(
        color: Theme.of(context).dividerColor,
        borderRadius: BorderRadius.circular(8),
      ),
      columnWidths: const {
        0: FlexColumnWidth(2),
        1: FlexColumnWidth(1),
      },
      children: [
        TableRow(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
          children: [
            _cell('Nutriente', context, isHeader: true),
            _cell('Quantidade', context, isHeader: true),
          ],
        ),
        for (var i = 0; i < rows.length; i++)
          TableRow(
            decoration: BoxDecoration(
              color: i.isOdd
                  ? Theme.of(context).colorScheme.surface
                  : Theme.of(context).colorScheme.surfaceContainerLowest,
            ),
            children: [
              _cell(rows[i].label, context),
              _cell(_formatMacroValue(rows[i].value!, rows[i].unit), context),
            ],
          ),
      ],
    );
  }

  Widget _cell(String text, BuildContext context, {bool isHeader = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Text(
        text,
        style: isHeader
            ? Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                )
            : Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }

  String _formatMacroValue(double v, String unit) {
    final formatted =
        (v % 1 == 0) ? v.toInt().toString() : v.toStringAsFixed(1);
    return '$formatted $unit';
  }
}