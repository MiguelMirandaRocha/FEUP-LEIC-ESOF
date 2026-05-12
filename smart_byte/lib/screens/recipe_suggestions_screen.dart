import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/recipes_service.dart';
import '../widgets/recipe_card.dart';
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
                return RecipeCard(
                  recipe: recipe,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => RecipeDetailsScreen(recipe: recipe),
                      ),
                    );
                  },
                );
              },
              childCount: filtered.length,
            ),
          ),
        );
      },
    );
  }
}

