// lib/screens/pantry_screen.dart
import 'package:flutter/material.dart';
import 'models/ingredient.dart';
import 'widgets/ingredient_card.dart';
import 'widgets/catalog_center_dialog.dart';

enum _DemoPantrySort { expiry, alphabetical }

extension on _DemoPantrySort {
  String get label => switch (this) {
        _DemoPantrySort.expiry => 'Validade',
        _DemoPantrySort.alphabetical => 'A–Z',
      };

  IconData get icon => switch (this) {
        _DemoPantrySort.expiry => Icons.calendar_today_outlined,
        _DemoPantrySort.alphabetical => Icons.sort_by_alpha,
      };

  String? get sortSubtitle => switch (this) {
        _DemoPantrySort.expiry => 'Primeiro a expirar',
        _DemoPantrySort.alphabetical => 'Nome A–Z',
      };
}

class PantryScreen extends StatefulWidget {
  final List<Ingredient> items;

  const PantryScreen({super.key, required this.items});

  @override
  _PantryScreenState createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  _DemoPantrySort _sort = _DemoPantrySort.expiry;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    final q = query.trim();
    setState(() => _isSearching = q.isNotEmpty);
  }

  Future<void> _showSortDialog(BuildContext context) async {
    final picked = await showDialog<_DemoPantrySort>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => CatalogCenterDialog<_DemoPantrySort>(
        title: 'Ordenar',
        options: _DemoPantrySort.values,
        isSelected: (m) => m == _sort,
        icon: (m) => m.icon,
        label: (m) => m.label,
        subtitle: (m) => m.sortSubtitle,
        optionKey: (m) => Key('pantryScreenSort_${m.name}'),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _sort = picked);
  }

  List<Ingredient> get _filteredItems {
    final q = _searchController.text.trim().toLowerCase();
    final filtered = widget.items
        .where((item) => q.isEmpty || item.name.toLowerCase().contains(q))
        .toList();

    if (_sort == _DemoPantrySort.expiry) {
      filtered.sort((a, b) => a.expirationDate.compareTo(b.expirationDate));
    } else {
      filtered.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Despensa')),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SearchBar(
                controller: _searchController,
                leading: const Icon(Icons.search),
                hintText: 'Procurar…',
                onChanged: _performSearch,
                onSubmitted: _performSearch,
                trailing: [
                  if (_isSearching)
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _isSearching = false);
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
                    'Itens',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const Spacer(),
                  IconButton(
                    key: const Key('pantryScreenSortButton'),
                    tooltip: 'Ordenar',
                    onPressed: () => _showSortDialog(context),
                    icon: Icon(
                      Icons.sort,
                      color: _sort == _DemoPantrySort.expiry ? null : cs.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            sliver: SliverGrid.builder(
              itemCount: _filteredItems.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.78,
              ),
              itemBuilder: (context, index) {
                final item = _filteredItems[index];
                return IngredientCard(
                  ingredient: item,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
