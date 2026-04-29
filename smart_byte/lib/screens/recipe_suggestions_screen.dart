import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/recipes_service.dart';
import 'recipe_details_screen.dart';

class RecipeSuggestionsScreen extends StatefulWidget {
  const RecipeSuggestionsScreen({super.key});

  @override
  State<RecipeSuggestionsScreen> createState() => _RecipeSuggestionsScreenState();
}

class _RecipeSuggestionsScreenState extends State<RecipeSuggestionsScreen> {
  final RecipesService _recipesService = RecipesService();
  final TextEditingController _searchController = TextEditingController();
  
  bool _isSearching = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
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
    return Scaffold(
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
          _buildCatalog(),
        ],
      ),
    );
  }

  Widget _buildCatalog() {
    if (!_recipesService.isSignedIn) {
      return const SliverFillRemaining(
        child: Center(child: Text('Inicia sessão para ver receitas.')),
      );
    }

    return StreamBuilder<List<Recipe>>(
      stream: _recipesService.watchRecipes(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return SliverFillRemaining(
            child: Center(child: Text('Erro: ${snapshot.error}')),
          );
        }
        if (!snapshot.hasData) {
          return const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final all = snapshot.data ?? const <Recipe>[];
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
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  q.isEmpty
                      ? 'Ainda não há receitas no Firestore.\n'
                          'Faz upload com lib/db_recipes/upload_recipes.js\n'
                          'e confirma regras deployadas.'
                      : 'Sem resultados para a tua pesquisa.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
            ),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.78,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final recipe = filtered[index];
                return _RecipeCard(recipe: recipe);
              },
              childCount: filtered.length,
            ),
          ),
        );
      },
    );
  }
}

class _RecipeCard extends StatelessWidget {
  final Recipe recipe;
  const _RecipeCard({required this.recipe});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => RecipeDetailsScreen(recipe: recipe),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: (recipe.image != null && recipe.image!.isNotEmpty)
                  ? (recipe.image!.startsWith('http'))
                      ? Image.network(
                          recipe.image!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.fastfood, size: 50),
                        )
                      : Image.asset(
                          recipe.image!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.fastfood, size: 50),
                        )
                  : Container(
                      color: Colors.grey,
                      child: const Icon(Icons.fastfood, size: 50, color: Colors.white),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  recipe.title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  recipe.difficulty,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 14, color: Colors.blue),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        recipe.estimatedTime,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${recipe.portions} porções',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
            ),
          ],
        ),
      ),
    );
  }
}
