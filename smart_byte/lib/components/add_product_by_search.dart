import 'package:flutter/material.dart';

import '../models/ingredient_type.dart';
import '../services/ingredient_types_service.dart';
import '../utils/expiry_suggestion.dart';
import '../widgets/expiry_picker_sheet.dart';

/// Add a pantry item from the shared `ingredient_types` catalog (PT/EN + units).
class AddProductBySearch extends StatefulWidget {
  const AddProductBySearch({
    super.key,
    required this.ingredientTypesService,
    this.onAddIngredientType,
  });

  final IngredientTypesService ingredientTypesService;

  /// Called when the user confirms add. Expiry date is required.
  final void Function(
    IngredientType type,
    String? brand,
    String expiryDate,
    int quantity,
  )? onAddIngredientType;

  @override
  State<AddProductBySearch> createState() => _AddProductBySearchState();
}

class _AddProductBySearchState extends State<AddProductBySearch> {
  IngredientType? _selectedType;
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
    final suggestedDays = suggestExpiryDaysForIngredientType(_selectedType) ?? 7;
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
    FocusScope.of(context).unfocus();
    if (picked != null) setState(() => _userPickedExpiry = picked);
  }

  void _clearSelection() {
    setState(() {
      _selectedType = null;
      _userPickedExpiry = null;
      _brandController.clear();
      _quantity = 1;
    });
  }

  Iterable<IngredientType> _filterOptions(String query, List<IngredientType> all) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const Iterable<IngredientType>.empty();
    return all.where(
      (t) =>
          t.namePt.toLowerCase().contains(q) || t.nameEn.toLowerCase().contains(q),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<IngredientType>>(
      stream: widget.ingredientTypesService.watchIngredientTypes(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Erro ao carregar ingredientes: ${snapshot.error}'),
          );
        }
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(48),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final catalog = snapshot.data!;

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Autocomplete<IngredientType>(
                  optionsBuilder: (text) =>
                      _filterOptions(text.text, catalog),
                  displayStringForOption: (o) =>
                      '${o.namePt} — ${o.nameEn} (${o.units})',
                  onSelected: (selection) {
                    setState(() {
                      _selectedType = selection;
                      _userPickedExpiry = null;
                      _quantity = 1;
                    });
                    _autoController?.text =
                        '${selection.namePt} — ${selection.nameEn} (${selection.units})';
                    _autoFocusNode?.unfocus();
                    FocusScope.of(context).unfocus();
                  },
                  fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                    _autoController = controller;
                    _autoFocusNode = focusNode;
                    return TextField(
                      controller: controller,
                      focusNode: focusNode,
                      readOnly: _selectedType != null,
                      decoration: InputDecoration(
                        labelText: 'Procurar ingrediente (PT ou EN)',
                        hintText: 'Ex: leite, rice, iogurte',
                        prefixIcon: const Icon(Icons.search),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(_selectedType == null ? Icons.clear : Icons.edit),
                          onPressed: () {
                            if (_selectedType != null) {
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
                          constraints: const BoxConstraints(maxHeight: 280),
                          child: ListView.builder(
                            padding: const EdgeInsets.all(8),
                            itemCount: options.length,
                            itemBuilder: (context, index) {
                              final opt = options.elementAt(index);
                              return ListTile(
                                title: Text(opt.namePt),
                                subtitle: Text('${opt.nameEn} · ${opt.units}'),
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
                if (_selectedType != null) ...[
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
                                      _selectedType!.namePt,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _selectedType!.nameEn,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Unidade: ${_selectedType!.units} · tag ${_selectedType!.tagId}',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: _clearSelection,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Text(
                                'Quantidade',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              const Spacer(),
                              IconButton(
                                onPressed: _quantity > 1
                                    ? () => setState(() => _quantity--)
                                    : null,
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text(
                                '$_quantity',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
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
                            _userPickedExpiry != null
                                ? 'Validade: ${_formatExpiry(_userPickedExpiry!)}'
                                : 'Validade: (obrigatório)',
                            style: TextStyle(
                              fontSize: 12,
                              fontStyle: _userPickedExpiry == null
                                  ? FontStyle.italic
                                  : FontStyle.normal,
                              color: _userPickedExpiry == null ? Colors.red : null,
                            ),
                          ),
                          const SizedBox(height: 6),
                          OutlinedButton.icon(
                            onPressed: _pickExpiryDate,
                            icon: const Icon(Icons.calendar_today, size: 18),
                            label: Text(
                              _userPickedExpiry == null
                                  ? 'Definir validade'
                                  : 'Alterar validade',
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: (_userPickedExpiry == null ||
                                    widget.onAddIngredientType == null ||
                                    _adding)
                                ? null
                                : () async {
                                    final now = DateTime.now();
                                    final nowOnlyDate = DateTime(now.year, now.month, now.day);
                                    final pickedOnlyDate = DateTime(_userPickedExpiry!.year, _userPickedExpiry!.month, _userPickedExpiry!.day);

                                    if (pickedOnlyDate.isBefore(nowOnlyDate)) {
                                      final bool? confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text('Item Expirado'),
                                          content: const Text('Este item já passou da data de validade. Tens a certeza que queres adicioná-lo?'),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, false),
                                              child: const Text('Cancelar'),
                                            ),
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, true),
                                              child: const Text('Confirmar'),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirm != true) return;
                                    }

                                    setState(() => _adding = true);
                                    try {
                                      widget.onAddIngredientType!(
                                        _selectedType!,
                                        _brandController.text,
                                        _formatExpiry(_userPickedExpiry!),
                                        _quantity,
                                      );
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Alimento adicionado aos teus.'),
                                          ),
                                        );
                                      }
                                      _clearSelection();
                                      _autoController?.clear();
                                    } finally {
                                      if (mounted) setState(() => _adding = false);
                                    }
                                  },
                            icon: _adding
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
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
      },
    );
  }
}
