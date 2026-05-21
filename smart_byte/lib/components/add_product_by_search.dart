import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/ingredient_tag.dart';
import '../models/ingredient_type.dart';
import '../services/ingredient_types_service.dart';
import '../services/user_custom_ingredient_types_service.dart';
import '../utils/expiry_suggestion.dart';
import '../widgets/expiry_picker_sheet.dart';

/// Add a pantry item from the shared `ingredient_types` catalog (PT/EN + units).
class AddProductBySearch extends StatefulWidget {
  const AddProductBySearch({
    super.key,
    required this.ingredientTypesService,
    this.customIngredientTypesService,
    this.onAddIngredientType,
  });

  final IngredientTypesService ingredientTypesService;
  final UserCustomIngredientTypesService? customIngredientTypesService;

  /// Called when the user confirms add. Expiry date is required.
  final Future<void> Function(
    IngredientType type,
    String? brand,
    String expiryDate,
    int quantity,
    double? amount,
  )? onAddIngredientType;

  @override
  State<AddProductBySearch> createState() => _AddProductBySearchState();
}

class _AddProductBySearchState extends State<AddProductBySearch> {
  IngredientType? _selectedType;
  DateTime? _userPickedExpiry;
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  int _quantity = 1;
  bool _adding = false;

  TextEditingController? _autoController;
  FocusNode? _autoFocusNode;

  @override
  void dispose() {
    _brandController.dispose();
    _amountController.dispose();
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
      _amountController.clear();
      _quantity = 1;
    });
  }

  double? _parseAmount() {
    final raw = _amountController.text.trim();
    if (raw.isEmpty) return null;
    final normalized = raw.replaceAll(',', '.');
    final v = double.tryParse(normalized);
    if (v == null || v <= 0) return null;
    return v;
  }

  Iterable<IngredientType> _filterOptions(String query, List<IngredientType> all) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const Iterable<IngredientType>.empty();
    return all.where(
      (t) =>
          t.namePt.toLowerCase().contains(q) || t.nameEn.toLowerCase().contains(q),
    );
  }

  Future<void> _openCreateCustomDialog() async {
    final svc = widget.customIngredientTypesService;
    if (svc == null) return;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inicia sessão para criar ingredientes personalizados.')),
      );
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) => _CreateCustomIngredientDialog(
        ingredientTypesService: widget.ingredientTypesService,
        customIngredientTypesService: svc,
        userId: uid,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnap) {
        final uid = authSnap.data?.uid;
        return StreamBuilder<List<IngredientType>>(
          stream: widget.ingredientTypesService.watchIngredientTypes(userId: uid),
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
                    if (widget.customIngredientTypesService != null) ...[
                      OutlinedButton.icon(
                        onPressed: _openCreateCustomDialog,
                        icon: const Icon(Icons.add_circle_outline),
                        label: const Text('Criar ingrediente personalizado'),
                      ),
                      const SizedBox(height: 12),
                    ],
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
                                subtitle: Text(
                                  '${opt.nameEn} · ${opt.units}'
                                  '${opt.isCustom ? ' · personalizado' : ''}',
                                ),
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
                                      'Unidade: ${_selectedType!.units}',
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
                                'Unidades',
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
                            controller: _amountController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Quantidade (opcional)',
                              hintText: 'Ex: 250',
                              border: const OutlineInputBorder(),
                              suffixText: _selectedType!.units,
                            ),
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
                                      await widget.onAddIngredientType!(
                                        _selectedType!,
                                        _brandController.text,
                                        _formatExpiry(_userPickedExpiry!),
                                        _quantity,
                                        _parseAmount(),
                                      );
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Alimento adicionado aos teus.'),
                                        ),
                                      );
                                      _clearSelection();
                                      _autoController?.clear();
                                    } catch (e) {
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Erro ao adicionar: $e')),
                                      );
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
      },
    );
  }
}

class _CreateCustomIngredientDialog extends StatefulWidget {
  const _CreateCustomIngredientDialog({
    required this.ingredientTypesService,
    required this.customIngredientTypesService,
    required this.userId,
  });

  final IngredientTypesService ingredientTypesService;
  final UserCustomIngredientTypesService customIngredientTypesService;
  final String userId;

  @override
  State<_CreateCustomIngredientDialog> createState() =>
      _CreateCustomIngredientDialogState();
}

class _CreateCustomIngredientDialogState extends State<_CreateCustomIngredientDialog> {
  static const Duration _pickerNetworkTimeout = Duration(seconds: 12);

  final _formKey = GlobalKey<FormState>();
  final _namePt = TextEditingController();
  final _nameEn = TextEditingController();
  final _shelf = TextEditingController();
  final _image = TextEditingController();
  bool _saving = false;

  List<IngredientTag>? _tags;
  List<String>? _unitsList;
  int? _selectedTagId;
  String? _selectedUnit;
  String? _pickerLoadError;

  @override
  void initState() {
    super.initState();
    _loadPickers();
  }

  Future<void> _loadPickers() async {
    try {
      List<IngredientTag> tags;
      try {
        tags = await widget.ingredientTypesService
            .fetchIngredientTags()
            .timeout(_pickerNetworkTimeout);
      } on TimeoutException {
        tags = await widget.ingredientTypesService.loadBundledTags();
      }

      List<String> units;
      try {
        units = await widget.ingredientTypesService
            .fetchDistinctUnits()
            .timeout(_pickerNetworkTimeout);
      } on TimeoutException {
        units = List<String>.from(IngredientTypesService.fallbackPickerUnits);
      }

      if (tags.isEmpty) {
        tags = await widget.ingredientTypesService.loadBundledTags();
      }
      if (tags.isEmpty) {
        tags = List<IngredientTag>.from(IngredientTag.fallbackCatalog);
      }
      if (units.isEmpty) {
        units = List<String>.from(IngredientTypesService.fallbackPickerUnits);
      }

      if (!mounted) return;

      IngredientTag? defaultTag;
      for (final t in tags) {
        if (t.id == 9) {
          defaultTag = t;
          break;
        }
      }
      final pickedTag = defaultTag ?? tags.last;

      setState(() {
        _tags = tags;
        _unitsList = units;
        _selectedTagId = pickedTag.id;
        _selectedUnit =
            units.contains('g') ? 'g' : (units.isNotEmpty ? units.first : 'g');
        _pickerLoadError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pickerLoadError = '$e';
        _tags = List<IngredientTag>.from(IngredientTag.fallbackCatalog);
        _unitsList = List<String>.from(IngredientTypesService.fallbackPickerUnits);
        _selectedTagId = 9;
        _selectedUnit = 'g';
      });
    }
  }

  @override
  void dispose() {
    _namePt.dispose();
    _nameEn.dispose();
    _shelf.dispose();
    _image.dispose();
    super.dispose();
  }

  int? _parseOptionalPositiveInt(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return null;
    final v = int.tryParse(t);
    if (v == null || v < 1) return null;
    return v;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTagId == null || _selectedUnit == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escolhe categoria e unidade.')),
      );
      return;
    }

    final tag = _selectedTagId!;
    final shelf = _parseOptionalPositiveInt(_shelf.text);

    setState(() => _saving = true);
    try {
      final catalog = await widget.ingredientTypesService
          .loadCatalogForCustomIngredientUniqueness(widget.userId);
      await widget.customIngredientTypesService.addCustomIngredientType(
        fullCatalog: catalog,
        namePt: _namePt.text,
        nameEn: _nameEn.text,
        tagId: tag,
        units: _selectedUnit!,
        suggestedShelfLifeDays: shelf,
        imageUrl: _image.text.trim().isEmpty ? null : _image.text.trim(),
      );
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Ingrediente personalizado criado.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tags = _tags;
    final units = _unitsList;
    final pickersReady =
        tags != null && tags.isNotEmpty && units != null && units.isNotEmpty;

    return AlertDialog(
      title: const Text('Novo ingrediente personalizado'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_pickerLoadError != null) ...[
                Text(
                  'Aviso: não foi possível carregar categorias do servidor; a usar valores locais. ($_pickerLoadError)',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (!pickersReady)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
              TextFormField(
                controller: _namePt,
                decoration: const InputDecoration(
                  labelText: 'Nome (PT)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Obrigatório' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _nameEn,
                decoration: const InputDecoration(
                  labelText: 'Nome (EN)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Obrigatório' : null,
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Categoria',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: tags
                    .map(
                      (t) => ChoiceChip(
                        label: Text(t.name),
                        selected: _selectedTagId == t.id,
                        onSelected: (selected) {
                          if (selected) setState(() => _selectedTagId = t.id);
                        },
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Unidade de medida',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: units
                    .map(
                      (u) => ChoiceChip(
                        label: Text(u),
                        selected: _selectedUnit == u,
                        onSelected: (selected) {
                          if (selected) setState(() => _selectedUnit = u);
                        },
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _shelf,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Vida útil sugerida (dias, opcional)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.isEmpty) return null;
                  if (_parseOptionalPositiveInt(t) == null) {
                    return 'Número inteiro ≥ 1';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _image,
                decoration: const InputDecoration(
                  labelText:
                      'Imagem — URL ou asset (ex.: assets/…/foto.png) (opcional)',
                  border: OutlineInputBorder(),
                ),
              ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: (_saving || !pickersReady) ? null : _submit,
          child: _saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Guardar'),
        ),
      ],
    );
  }
}
