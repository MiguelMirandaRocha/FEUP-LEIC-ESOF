import 'dart:async';

import 'package:flutter/material.dart';
import 'package:openfoodfacts/openfoodfacts.dart';

import '../utils/expiry_suggestion.dart';
import '../widgets/expiry_picker_sheet.dart';

/// Add a product by searching by name. Shows Open Food Facts results as you type
/// so you pick a predefined product (avoids duplicates with different names).
class AddProductBySearch extends StatefulWidget {
  const AddProductBySearch({super.key, this.onAddToMyFoods});

  /// Same as BarCode: called when user adds the product. Passes barcode, product and optional expiry.
  final void Function(String barcode, Product product, String? expiryDate)? onAddToMyFoods;

  @override
  State<AddProductBySearch> createState() => _AddProductBySearchState();
}

class _AddProductBySearchState extends State<AddProductBySearch> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  List<Product> _results = [];
  bool _searching = false;
  String? _searchError;
  Product? _selectedProduct;
  DateTime? _userPickedExpiry;
  bool _adding = false;

  Timer? _debounce;

  static const _debounceMs = 450;
  static const _minQueryLength = 2;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    final query = _searchController.text.trim();
    if (query.length < _minQueryLength) {
      setState(() {
        _results = [];
        _searchError = null;
        _selectedProduct = null;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: _debounceMs), () => _runSearch(query));
  }

  Future<void> _runSearch(String query) async {
    setState(() {
      _searching = true;
      _searchError = null;
      _selectedProduct = null;
      _userPickedExpiry = null;
    });

    try {
      OpenFoodAPIConfiguration.userAgent = UserAgent(
        name: 'Smart Byte',
        system: 'Flutter Device',
      );

      final config = ProductSearchQueryConfiguration(
        parametersList: [
          SearchTerms(terms: [query]),
          PageSize(size: 20),
        ],
        language: OpenFoodFactsLanguage.PORTUGUESE,
        fields: [ProductField.ALL],
        version: ProductQueryVersion.v3,
      );

      final result = await OpenFoodAPIClient.searchProducts(null, config);

      if (!mounted) return;
      setState(() {
        _results = result.products ?? [];
        _searching = false;
        if (_results.isEmpty) _searchError = 'Nenhum produto encontrado.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _results = [];
        _searchError = 'Erro ao pesquisar. Tenta outra vez.';
      });
    }
  }

  String _formatExpiry(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final suggestedDays = suggestExpiryDays(_selectedProduct);
    final DateTime? picked = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      builder: (context) => ExpiryPickerSheet(
        now: now,
        suggestedDays: suggestedDays,
        formatExpiry: _formatExpiry,
      ),
    );
    if (picked != null && mounted) setState(() => _userPickedExpiry = picked);
  }

  void _clearSelection() {
    setState(() {
      _selectedProduct = null;
      _userPickedExpiry = null;
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _searchController,
              focusNode: _searchFocus,
              decoration: InputDecoration(
                labelText: 'Pesquisar produto por nome',
                hintText: 'Ex: leite, massa, arroz',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _results = [];
                            _searchError = null;
                            _selectedProduct = null;
                          });
                        },
                      )
                    : null,
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (v) => _runSearch(v.trim()),
            ),
            const SizedBox(height: 12),

            if (_selectedProduct != null) ...[
              _SelectedProductCard(
                product: _selectedProduct!,
                userPickedExpiry: _userPickedExpiry,
                formatExpiry: _formatExpiry,
                onPickExpiry: _pickExpiryDate,
                onClear: _clearSelection,
                onAdd: widget.onAddToMyFoods == null
                    ? null
                    : () async {
                        setState(() => _adding = true);
                        try {
                          final expiry = _selectedProduct!.expirationDate != null &&
                                  _selectedProduct!.expirationDate!.isNotEmpty
                              ? _selectedProduct!.expirationDate
                              : _userPickedExpiry != null
                                  ? _formatExpiry(_userPickedExpiry!)
                                  : null;
                          final barcode = _selectedProduct!.barcode ?? '';
                          widget.onAddToMyFoods!(barcode, _selectedProduct!, expiry);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Alimento adicionado aos teus.')),
                            );
                            _clearSelection();
                            _searchController.clear();
                          }
                        } finally {
                          if (mounted) setState(() => _adding = false);
                        }
                      },
                adding: _adding,
              ),
            ] else ...[
              if (_searching)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_searchError != null)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(_searchError!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
                )
              else if (_searchController.text.trim().length < _minQueryLength)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Escreve pelo menos $_minQueryLength caracteres para pesquisar.',
                    style: TextStyle(color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                )
              else if (_results.isEmpty && !_searching)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Nenhum resultado. Tenta outro nome.',
                    style: TextStyle(color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ..._results.map((p) => _ProductTile(
                      product: p,
                      onTap: () => setState(() => _selectedProduct = p),
                    )),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = product.productName ?? 'Sem nome';
    final brand = product.brands ?? '';
    final imageUrl = product.imageFrontUrl;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: imageUrl != null && imageUrl.isNotEmpty
            ? Image.network(
                imageUrl,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.fastfood, size: 40),
              )
            : const Icon(Icons.fastfood, size: 40),
        title: Text(name),
        subtitle: brand.isNotEmpty ? Text(brand) : null,
        onTap: onTap,
      ),
    );
  }
}

class _SelectedProductCard extends StatelessWidget {
  const _SelectedProductCard({
    required this.product,
    required this.userPickedExpiry,
    required this.formatExpiry,
    required this.onPickExpiry,
    required this.onClear,
    required this.onAdd,
    required this.adding,
  });

  final Product product;
  final DateTime? userPickedExpiry;
  final String Function(DateTime) formatExpiry;
  final VoidCallback onPickExpiry;
  final VoidCallback onClear;
  final VoidCallback? onAdd;
  final bool adding;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (product.imageFrontUrl != null && product.imageFrontUrl!.isNotEmpty)
                  Image.network(product.imageFrontUrl!, height: 64, width: 64, fit: BoxFit.cover)
                else
                  const Icon(Icons.fastfood, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.productName ?? 'Sem nome',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (product.brands != null && product.brands!.isNotEmpty)
                        Text(product.brands!, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: onClear),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              product.expirationDate != null && product.expirationDate!.isNotEmpty
                  ? 'Data de validade (API): ${product.expirationDate}'
                  : userPickedExpiry != null
                      ? 'Data de validade: ${formatExpiry(userPickedExpiry!)}'
                      : 'Data de validade: não disponível na API',
              style: TextStyle(
                fontSize: 12,
                fontStyle: product.expirationDate == null && userPickedExpiry == null ? FontStyle.italic : null,
                color: product.expirationDate == null && userPickedExpiry == null ? Colors.grey : null,
              ),
            ),
            if (product.expirationDate == null || product.expirationDate!.isEmpty) ...[
              const SizedBox(height: 6),
              OutlinedButton.icon(
                onPressed: onPickExpiry,
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text(userPickedExpiry == null ? 'Definir data de validade (opcional)' : 'Alterar data'),
              ),
            ],
            const SizedBox(height: 16),
            if (onAdd != null)
              ElevatedButton.icon(
                onPressed: adding ? null : onAdd,
                icon: adding
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.add_circle_outline),
                label: Text(adding ? 'A adicionar...' : 'Adicionar aos meus alimentos'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
