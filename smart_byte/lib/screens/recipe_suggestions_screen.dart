import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/recipe.dart';
import '../services/recipes_service.dart';
import '../services/user_foods_service.dart';
import '../utils/pantry_index.dart';
import '../utils/recipe_recommendation.dart';
import '../widgets/recipe_card.dart';
import 'create_recipe_screen.dart';
import 'recipe_details_screen.dart';

class RecipeSuggestionsScreen extends StatefulWidget {
  const RecipeSuggestionsScreen({
    super.key,
    this.userIdStream,
    this.recipesStream,
    this.pantryStream,
  });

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
  final TextEditingController _searchController = TextEditingController();
  
  bool _isSearching = false;
  String _query = '';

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
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SearchBar(
                controller: _searchController,
                leading: const Icon(Icons.search),
                hintText: 'Search for recipes...',
                onChanged: (value) {
                  // Update live suggestions as the user types.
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
                        });
                      },
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  Text(
                    'Receitas',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const Spacer(),
                  if (_isSearching)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        child: Text(
                          'a pesquisar: "$_query"',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: cs.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          _buildCatalog(),
        ],
      ),
    );
  }

  Widget _buildCatalog() {
    return StreamBuilder<String?>(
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

                final width = MediaQuery.sizeOf(context).width;
                final crossAxisCount = width >= 900
                    ? 4
                    : width >= 650
                        ? 3
                        : 2;

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: crossAxisCount >= 3 ? 0.78 : 0.70,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final entry = ranked[index];
                        return RecipeCard(
                          recipe: entry.recipe,
                          matchScore: entry.matchScore,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    RecipeDetailsScreen(recipe: entry.recipe),
                              ),
                            );
                          },
                        );
                      },
                      childCount: ranked.length,
                    ),
                  ),
                );
              },
            );
          },
        );
      },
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
    return ConstrainedBox(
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
  }
}

