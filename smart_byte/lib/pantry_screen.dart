// lib/screens/pantry_screen.dart
import 'package:flutter/material.dart';
import 'models/ingredient.dart';
import 'widgets/ingredient_card.dart';

class PantryScreen extends StatefulWidget {
  final List<Ingredient> items;

  const PantryScreen({super.key, required this.items});

  @override
  _PantryScreenState createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen> {
  String _searchQuery = '';
  bool _orderByExpiration = true;

  List<Ingredient> get _filteredItems {
    final filtered = widget.items
        .where((item) =>
            item.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    if (_orderByExpiration) {
      filtered.sort((a, b) => a.expirationDate.compareTo(b.expirationDate));
    } else {
      filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Despensa')),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            _buildSearchAndSort(),
            const SizedBox(height: 12),
            Expanded(child: _buildGrid()),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndSort() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search items...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: Icon(
            _orderByExpiration ? Icons.calendar_today : Icons.sort_by_alpha,
            size: 28,
          ),
          tooltip: _orderByExpiration
              ? 'Order by expiration'
              : 'Order alphabetically',
          onPressed: () => setState(() => _orderByExpiration = !_orderByExpiration),
        ),
      ],
    );
  }

  Widget _buildGrid() {
    return GridView.builder(
      itemCount: _filteredItems.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // Changed from 4 to be consistent with PantryTab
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
    );
  }
}