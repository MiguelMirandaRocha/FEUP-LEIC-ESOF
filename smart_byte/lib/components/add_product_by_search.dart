import 'package:flutter/material.dart';

import '../catalog/predefined_foods.dart';
import '../models/predefined_food.dart';
import '../utils/expiry_suggestion.dart';
import '../widgets/expiry_picker_sheet.dart';

/// Add a product by searching a predefined catalog (Bring!-style).
/// This is instant (no network) and avoids duplicates with different names.
class AddProductBySearch extends StatefulWidget {
  const AddProductBySearch({super.key, this.onAddPredefinedFood});

  /// Called when user adds a predefined food. Expiry date is required.
  final void Function(PredefinedFood food, String? brand, String expiryDate, int quantity)? onAddPredefinedFood;

  @override
  State<AddProductBySearch> createState() => _AddProductBySearchState();
}

class _AddProductBySearchState extends State<AddProductBySearch> {
  PredefinedFood? _selectedFood;
  DateTime? _userPickedExpiry;
  final TextEditingController _brandController = TextEditingController();
  int _quantity = 1;
  bool _adding = false;

  TextEditingController? _autoController;
  FocusNode? _autoFocusNode;

  @override
  void dispose() {
    _brandController.dispose();
    super.dispose();
  }

  String _formatExpiry(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final suggestedDays = suggestExpiryDaysForPredefined(_selectedFood);
    final DateTime? picked = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      builder: (context) => ExpiryPickerSheet(
        now: now,
        suggestedDays: suggestedDays,
        formatExpiry: _formatExpiry,
      ),
    );
    if (!mounted) return;
    // Avoid the autocomplete reopening after closing the bottom sheet.
    FocusScope.of(context).unfocus();
    if (picked != null) setState(() => _userPickedExpiry = picked);
  }

  void _clearSelection() {
    setState(() {
      _selectedFood = null;
      _userPickedExpiry = null;
      _brandController.clear();
      _quantity = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Autocomplete<PredefinedFood>(
              optionsBuilder: (text) {
                final q = text.text.trim().toLowerCase();
                if (q.isEmpty) return const Iterable<PredefinedFood>.empty();
                return kPredefinedFoods.where((f) => f.name.toLowerCase().contains(q));
              },
              displayStringForOption: (o) => o.name,
              onSelected: (selection) {
                setState(() {
                  _selectedFood = selection;
                  _userPickedExpiry = null;
                  _quantity = 1;
                });
                // Hide options & keep selected item visible.
                _autoController?.text = selection.name;
                _autoFocusNode?.unfocus();
                FocusScope.of(context).unfocus();
              },
              fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                _autoController = controller;
                _autoFocusNode = focusNode;
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  readOnly: _selectedFood != null,
                  decoration: InputDecoration(
                    labelText: 'Procurar alimento predefinido',
                    hintText: 'Ex: leite, massa, arroz',
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(_selectedFood == null ? Icons.clear : Icons.edit),
                      onPressed: () {
                        if (_selectedFood != null) {
                          _clearSelection();
                          controller.clear();
                          FocusScope.of(context).requestFocus(focusNode);
                        } else {
                          controller.clear();
                          _clearSelection();
                        }
                      },
                    ),
                  ),
                );
              },
              optionsViewBuilder: (context, onSelected, options) {
                return Align(
                  alignment: Alignment.topLeft,
                  child: Material(
                    elevation: 4,
                    borderRadius: BorderRadius.circular(12),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 260),
                      child: ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: options.length,
                        itemBuilder: (context, index) {
                          final opt = options.elementAt(index);
                          return ListTile(
                            title: Text(opt.name),
                            subtitle: Text(opt.tags.join(', ')),
                            onTap: () => onSelected(opt),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            if (_selectedFood != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedFood!.name,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text('Tags: ${_selectedFood!.tags.join(', ')}', style: Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                          ),
                          IconButton(icon: const Icon(Icons.close), onPressed: _clearSelection),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Text('Quantidade', style: TextStyle(fontWeight: FontWeight.w600)),
                          const Spacer(),
                          IconButton(
                            onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('$_quantity', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          IconButton(
                            onPressed: () => setState(() => _quantity++),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _brandController,
                        decoration: const InputDecoration(
                          labelText: 'Marca (opcional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _userPickedExpiry != null ? 'Validade: ${_formatExpiry(_userPickedExpiry!)}' : 'Validade: (obrigatório)',
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: _userPickedExpiry == null ? FontStyle.italic : FontStyle.normal,
                          color: _userPickedExpiry == null ? Colors.red : null,
                        ),
                      ),
                      const SizedBox(height: 6),
                      OutlinedButton.icon(
                        onPressed: _pickExpiryDate,
                        icon: const Icon(Icons.calendar_today, size: 18),
                        label: Text(_userPickedExpiry == null ? 'Definir validade' : 'Alterar validade'),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: (_userPickedExpiry == null || widget.onAddPredefinedFood == null || _adding)
                            ? null
                            : () async {
                                setState(() => _adding = true);
                                try {
                                  widget.onAddPredefinedFood!(
                                    _selectedFood!,
                                    _brandController.text,
                                    _formatExpiry(_userPickedExpiry!),
                                    _quantity,
                                  );
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Alimento adicionado aos teus.')),
                                    );
                                  }
                                  _clearSelection();
                                } finally {
                                  if (mounted) setState(() => _adding = false);
                                }
                              },
                        icon: _adding
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.add_circle_outline),
                        label: Text(_adding ? 'A adicionar...' : 'Adicionar aos meus alimentos'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
