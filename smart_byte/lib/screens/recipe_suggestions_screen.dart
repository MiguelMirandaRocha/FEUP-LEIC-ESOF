import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/recipe.dart';
import '../services/recipes_service.dart';
import '../services/user_foods_service.dart';
import '../services/user_ratings_service.dart';
import '../utils/pantry_index.dart';
import '../utils/recipe_catalog_utils.dart';
import '../utils/recipe_recommendation.dart';
import '../widgets/catalog_center_dialog.dart';
import '../widgets/recipe_card.dart';
import 'create_recipe_screen.dart';
import 'recipe_details_screen.dart';
import '../theme/app_theme.dart';

/// Bottom padding for the recipe catalog scroll: system gesture/nav bar
/// ([MediaQuery.viewPadding]) is still reported when the parent uses
/// [SafeArea(bottom: false)] on the tab body, plus reserve for the extended FAB.
double recipeCatalogBottomScrollPadding(BuildContext context) {
  const extendedFabReserve = 88.0;
  return 16 + extendedFabReserve;
}

class RecipeSuggestionsScreen extends StatefulWidget {
  const RecipeSuggestionsScreen({
    super.key,
    this.userIdStream,
    this.recipesStream,
    this.pantryStream,
    this.ratingsStream,
  });

  /// Test hook: override how user recipe ratings are loaded for grouping.
  /// In production, defaults to [UserRatingsService.watchAllRatings] (uses
  /// [FirebaseAuth.currentUser], not the [userIdStream] uid).
  final Stream<Map<String, int>> Function(String uid)? ratingsStream;

  /// Test hook: override how we observe "current user id".
  /// In production, this defaults to `FirebaseAuth.instance.authStateChanges()`.
  final Stream<String?>? userIdStream;

  /// Test hook: override how recipes are loaded for a given uid.
  /// In production, this defaults to `RecipesService().watchRecipes(userId: uid)`.
  final Stream<List<Recipe>> Function(String uid)? recipesStream;

  /// Test hook: override pantry food docs for ranking.
  /// In production, defaults to [UserFoodsService.watchFoods].
  final Stream<List<Map<String, dynamic>>> Function(String uid)? pantryStream;

  @override
  State<RecipeSuggestionsScreen> createState() => _RecipeSuggestionsScreenState();
}

class _RecipeSuggestionsScreenState extends State<RecipeSuggestionsScreen> {
  RecipesService? _recipesService;
  RecipesService get _recipesSvc => _recipesService ??= RecipesService();
  UserFoodsService? _foodsService;
  UserFoodsService get _foodsSvc => _foodsService ??= UserFoodsService();
  UserRatingsService? _ratingsService;
  UserRatingsService get _ratingsSvc => _ratingsService ??= UserRatingsService();
  final TextEditingController _searchController = TextEditingController();

  bool _isSearching = false;
  String _query = '';
  RecipeSortSelection _sortSelection = const RecipeSortSelection();
  RecipeGroupMode _groupMode = RecipeGroupMode.none;

  /// When grouping is active: `null` = browse group cards; non-null = inside a group.
  String? _openGroupTitle;

  late final Stream<String?> _userIdStream;

  @override
  void initState() {
    super.initState();
    _userIdStream = (widget.userIdStream ??
            FirebaseAuth.instance.authStateChanges().map((u) => u?.uid))
        .asBroadcastStream();
  }

  void _performSearch(String query) {
    final q = query.trim();
    if (q.isEmpty) {
      setState(() {
        _isSearching = false;
        _query = '';
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _query = q;
      _openGroupTitle = null;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showSortDialog(BuildContext context) async {
    final picked = await showDialog<RecipeSortCategory>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => CatalogCenterDialog<RecipeSortCategory>(
        title: 'Ordenar',
        options: RecipeSortCategoryExt.menuValues,
        isSelected: (c) => c == _sortSelection.category,
        icon: (c) => c.icon,
        label: (c) => c.label,
        subtitle: (c) {
          if (c == _sortSelection.category) {
            return _sortSelection.category.directionHint(_sortSelection.ascending);
          }
          return c.directionHint(c.defaultAscending);
        },
        optionKey: (c) => Key('sortOption_${c.name}'),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _sortSelection = _sortSelection.selectCategory(picked));
  }

  Future<void> _showGroupDialog(BuildContext context) async {
    final picked = await showDialog<RecipeGroupMode>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => CatalogCenterDialog<RecipeGroupMode>(
        title: 'Agrupar',
        options: RecipeGroupMode.values,
        isSelected: (m) => m == _groupMode,
        icon: (m) => m.icon,
        label: (m) => m.label,
        subtitle: (_) => null,
        optionKey: (m) => Key('groupOption_${m.name}'),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _groupMode = picked;
      _openGroupTitle = null;
    });
  }

  void _openGroup(String title) {
    setState(() => _openGroupTitle = title);
  }

  void _closeGroup() {
    setState(() => _openGroupTitle = null);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      floatingActionButton: StreamBuilder<String?>(
        stream: _userIdStream,
        builder: (context, snap) {
          final uid = snap.data;
          if (uid == null || uid.isEmpty) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            onPressed: () async {
              final created = await Navigator.of(context).push<bool>(
                MaterialPageRoute(builder: (_) => const CreateRecipeScreen()),
              );
              if (!context.mounted) return;
              if (created == true) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Receita personalizada criada.')),
                );
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('Criar receita'),
          );
        },
      ),
      body: SafeArea(
        child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: SearchBar(
                controller: _searchController,
                leading: const Icon(Icons.search),
                hintText: 'Procurar receitas…',
                onChanged: (value) {
                  _performSearch(value);
                },
                onSubmitted: _performSearch,
                trailing: [
                  if (_isSearching)
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _isSearching = false;
                          _query = '';
                          _openGroupTitle = null;
                        });
                      },
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  Text(
                    'Receitas',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const Spacer(),
                  IconButton(
                    key: const Key('recipeSortButton'),
                    tooltip: 'Ordenar',
                    onPressed: () => _showSortDialog(context),
                    icon: Icon(
                      Icons.sort,
                      color: _sortSelection.isDefault
                          ? null
                          : cs.primary,
                    ),
                  ),
                  IconButton(
                    key: const Key('recipeGroupButton'),
                    tooltip: 'Agrupar',
                    onPressed: () => _showGroupDialog(context),
                    icon: Icon(
                      Icons.dashboard_customize_outlined,
                      color: _groupMode == RecipeGroupMode.none
                          ? null
                          : cs.primary,
                    ),
                  ),
                  if (_isSearching)
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            child: Text(
                              'a pesquisar: "$_query"',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: cs.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          ..._buildCatalog(),
        ],
      ),
      ),
    );
  }

  List<Widget> _buildCatalog() {
    return [
      StreamBuilder<String?>(
        stream: _userIdStream,
        builder: (context, authSnap) {
          final uid = authSnap.data;
          if (uid == null || uid.isEmpty) {
            return const SliverFillRemaining(
              child: Center(child: Text('Inicia sessão para ver receitas.')),
            );
          }

          final pantryStream = widget.pantryStream ??
              ((_) => _foodsSvc.watchFoods().map(
                    (snap) => snap.docs
                        .map((d) => d.data())
                        .toList(growable: false),
                  ));

          return StreamBuilder<List<Recipe>>(
            stream: (widget.recipesStream ??
                ((u) => _recipesSvc.watchRecipes(userId: u)))(uid),
            builder: (context, recipesSnap) {
              if (recipesSnap.hasError) {
                return SliverFillRemaining(
                  child: Center(child: Text('Erro: ${recipesSnap.error}')),
                );
              }
              if (!recipesSnap.hasData) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              return StreamBuilder<List<Map<String, dynamic>>>(
                stream: pantryStream(uid),
                builder: (context, pantrySnap) {
                  if (pantrySnap.hasError) {
                    return SliverFillRemaining(
                      child: Center(child: Text('Erro: ${pantrySnap.error}')),
                    );
                  }
                  if (!pantrySnap.hasData) {
                    return const SliverFillRemaining(
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final all = recipesSnap.data ?? const <Recipe>[];
                  final q = _query.toLowerCase();
                  final filtered = q.isEmpty
                      ? all
                      : all
                          .where((r) =>
                              r.title.toLowerCase().contains(q) ||
                              r.description.toLowerCase().contains(q))
                          .toList(growable: false);

                  if (filtered.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: _EmptyState(
                            icon: q.isEmpty
                                ? Icons.menu_book_outlined
                                : Icons.search_off,
                            title: q.isEmpty
                                ? 'Ainda não há receitas'
                                : 'Sem resultados',
                            message: q.isEmpty
                                ? 'Se acabaste de configurar o projeto, faz upload do catálogo '
                                    'e confirma as regras do Firestore.'
                                : 'Não encontramos receitas para "$_query".',
                            actionLabel: _isSearching ? 'Limpar pesquisa' : null,
                            onAction: _isSearching
                                ? () {
                                    _searchController.clear();
                                    setState(() {
                                      _isSearching = false;
                                      _query = '';
                                    });
                                  }
                                : null,
                          ),
                        ),
                      ),
                    );
                  }

                  final pantryIndex =
                      buildPantryIndexFromFoodDocs(pantrySnap.data ?? const []);
                  final ranked = rankRecipes(filtered, pantryIndex);

                  Widget catalogSlivers({Map<String, int>? ratingsByDocId}) {
                    final sections = prepareRecipeCatalogFromSelection(
                      ranked,
                      _sortSelection,
                      _groupMode,
                      ratingsByDocId: ratingsByDocId,
                    );

                    final grouped = _groupMode != RecipeGroupMode.none;
                    if (grouped &&
                        _openGroupTitle != null &&
                        !sections.any((s) => s.title == _openGroupTitle)) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) _closeGroup();
                      });
                    }

                    return _RecipeCatalogSlivers(
                      sections: sections,
                      groupMode: _groupMode,
                      openGroupTitle: _openGroupTitle,
                      onGroupSelected: _openGroup,
                      onGroupBack: _closeGroup,
                      catalogBottomPadding:
                          recipeCatalogBottomScrollPadding(context),
                      onRecipeTap: (recipe) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => RecipeDetailsScreen(recipe: recipe),
                          ),
                        );
                      },
                    );
                  }

                  if (_groupMode == RecipeGroupMode.ratings) {
                    return StreamBuilder<Map<String, int>>(
                      stream: (widget.ratingsStream ??
                          ((String _) => _ratingsSvc.watchAllRatings()))(uid),
                      builder: (context, ratingsSnap) {
                        if (ratingsSnap.connectionState ==
                                ConnectionState.waiting &&
                            !ratingsSnap.hasData) {
                          return const SliverFillRemaining(
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        return catalogSlivers(
                          ratingsByDocId:
                              ratingsSnap.data ?? const <String, int>{},
                        );
                      },
                    );
                  }

                  return catalogSlivers();
                },
              );
            },
          );
        },
      ),
    ];
  }
}

class _RecipeCatalogSlivers extends StatelessWidget {
  const _RecipeCatalogSlivers({
    required this.sections,
    required this.groupMode,
    required this.openGroupTitle,
    required this.onGroupSelected,
    required this.onGroupBack,
    required this.catalogBottomPadding,
    required this.onRecipeTap,
  });

  final List<RecipeCatalogSection> sections;
  final RecipeGroupMode groupMode;
  final String? openGroupTitle;
  final ValueChanged<String> onGroupSelected;
  final VoidCallback onGroupBack;
  /// Extra bottom inset so the last cards clear the FAB and system nav bar.
  final double catalogBottomPadding;
  final void Function(Recipe recipe) onRecipeTap;

  bool get _isGrouped => groupMode != RecipeGroupMode.none;

  List<RecipeCatalogSection> get _groupSections =>
      sections.where((s) => s.title.isNotEmpty).toList(growable: false);

  RecipeCatalogSection? get _activeSection {
    if (openGroupTitle == null) return null;
    for (final s in _groupSections) {
      if (s.title == openGroupTitle) return s;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final recipeCrossCount = width >= 900 ? 4 : width >= 650 ? 3 : 2;
    final recipeGridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: recipeCrossCount,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: recipeCrossCount >= 3 ? 0.78 : 0.70,
    );

    if (!_isGrouped) {
      final items = sections.isNotEmpty ? sections.first.items : const <RankedRecipe>[];
      return _recipeGridSliver(
        context,
        items: items,
        gridDelegate: recipeGridDelegate,
        bottomPadding: catalogBottomPadding,
      );
    }

    if (openGroupTitle == null) {
      return _groupPickerSlivers(context);
    }

    final active = _activeSection;
    if (active == null) {
      return const SliverFillRemaining(
        child: Center(child: Text('Grupo não encontrado.')),
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 16, 8),
            child: Row(
              children: [
                IconButton(
                  key: const Key('recipeGroupBackButton'),
                  tooltip: 'Voltar aos grupos',
                  onPressed: onGroupBack,
                  icon: const Icon(Icons.arrow_back),
                ),
                Expanded(
                  child: Text(
                    active.title,
                    key: Key('recipeSectionTitle_${active.title}'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                Text(
                  '${active.items.length}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
        ),
        _recipeGridSliver(
          context,
          items: active.items,
          gridDelegate: recipeGridDelegate,
          bottomPadding: catalogBottomPadding,
        ),
      ],
    );
  }

  Widget _groupPickerSlivers(BuildContext context) {
    final groups = _groupSections;
    if (groups.isEmpty) {
      return const SliverFillRemaining(
        child: Center(child: Text('Sem grupos para mostrar.')),
      );
    }

    final width = MediaQuery.sizeOf(context).width;
    final crossCount = width >= 900 ? 3 : 2;

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, catalogBottomPadding),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossCount,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: crossCount >= 3 ? 1.35 : 1.25,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final section = groups[index];
            return _RecipeGroupCard(
              key: Key('recipeGroupCard_${section.title}'),
              title: section.title,
              recipeCount: section.items.length,
              groupIcon: groupMode.icon,
              previewRecipe: section.items.isNotEmpty
                  ? section.items.first.recipe
                  : null,
              onTap: () => onGroupSelected(section.title),
            );
          },
          childCount: groups.length,
        ),
      ),
    );
  }

  Widget _recipeGridSliver(
    BuildContext context, {
    required List<RankedRecipe> items,
    required SliverGridDelegate gridDelegate,
    required double bottomPadding,
  }) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding),
      sliver: SliverGrid(
        gridDelegate: gridDelegate,
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final entry = items[index];
            return RecipeCard(
              recipe: entry.recipe,
              matchScore: entry.matchScore,
              onTap: () => onRecipeTap(entry.recipe),
            );
          },
          childCount: items.length,
        ),
      ),
    );
  }
}

class _RecipeGroupCard extends StatelessWidget {
  const _RecipeGroupCard({
    super.key,
    required this.title,
    required this.recipeCount,
    required this.groupIcon,
    required this.onTap,
    this.previewRecipe,
  });

  final String title;
  final int recipeCount;
  final IconData groupIcon;
  final Recipe? previewRecipe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final countLabel =
        recipeCount == 1 ? '1 receita' : '$recipeCount receitas';

    return Material(
      color: cs.surfaceContainerLow,
      elevation: 1,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(groupIcon, size: 22, color: cs.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                ],
              ),
              const Spacer(),
              Text(
                countLabel,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              if (previewRecipe != null) ...[
                const SizedBox(height: 6),
                Text(
                  previewRecipe!.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final inner = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: cs.onSurfaceVariant, size: 30),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: cs.onSurfaceVariant),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            FilledButton.tonal(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) return inner;
    return TweenAnimationBuilder<double>(
      key: ValueKey<String>('$title-$message-${actionLabel ?? ''}'),
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.listReveal,
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - t)),
            child: child,
          ),
        );
      },
      child: inner,
    );
  }
}
