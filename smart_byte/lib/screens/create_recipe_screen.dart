import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/ingredient_type.dart';
import '../models/recipe.dart';
import '../services/ingredient_types_service.dart';
import '../services/user_custom_ingredient_types_service.dart';
import '../services/user_custom_recipes_service.dart';
import '../widgets/create_custom_ingredient_dialog.dart';

class CreateRecipeScreen extends StatefulWidget {
  const CreateRecipeScreen({
    super.key,
    this.initialRecipe,
    this.userIdOverride,
    this.ingredientCatalogStream,
    this.onSaveRecipe,
  });

  /// When non-null, the screen edits an existing custom recipe.
  final Recipe? initialRecipe;

  /// Test hook: bypass FirebaseAuth for widget tests.
  final String? userIdOverride;

  /// Test hook: provide a catalog stream without Firebase.
  final Stream<List<IngredientType>>? ingredientCatalogStream;

  /// Test hook: override the Firestore write.
  final Future<void> Function(Map<String, dynamic> recipeJson)? onSaveRecipe;

  @override
  State<CreateRecipeScreen> createState() => _CreateRecipeScreenState();
}

class _CreateRecipeScreenState extends State<CreateRecipeScreen> {
  IngredientTypesService? _ingredientTypesService;
  UserCustomIngredientTypesService? _customIngredientTypesService;
  UserCustomRecipesService? _customRecipesService;

  IngredientTypesService get _ingredientSvc =>
      _ingredientTypesService ??= IngredientTypesService();

  UserCustomIngredientTypesService get _customIngredientSvc =>
      _customIngredientTypesService ??= UserCustomIngredientTypesService();

  UserCustomRecipesService get _customRecipesSvc =>
      _customRecipesService ??= UserCustomRecipesService();

  final TextEditingController _title = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _estimatedTime = TextEditingController();
  final TextEditingController _image = TextEditingController();

  String _difficulty = 'medio';
  int _portions = 1;

  final List<RecipeIngredient> _ingredients = <RecipeIngredient>[];
  final List<TextEditingController> _steps = <TextEditingController>[
    TextEditingController(),
  ];

  List<IngredientType> _latestCatalog = const <IngredientType>[];
  bool _saving = false;

  bool get _isEditing => widget.initialRecipe != null;

  @override
  void initState() {
    super.initState();
    final r = widget.initialRecipe;
    if (r == null) return;

    _title.text = r.title;
    _description.text = r.description;
    _estimatedTime.text = r.estimatedTime;
    _image.text = r.image ?? '';
    _difficulty = r.difficulty.trim().isEmpty ? 'medio' : r.difficulty.trim();
    _portions = r.portions < 1 ? 1 : r.portions;

    _ingredients
      ..clear()
      ..addAll(r.ingredients);

    for (final c in _steps) {
      c.dispose();
    }
    _steps
      ..clear()
      ..addAll(
        (r.steps.isEmpty ? [''] : r.steps)
            .map((s) => TextEditingController(text: s)),
      );
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _estimatedTime.dispose();
    _image.dispose();
    for (final c in _steps) {
      c.dispose();
    }
    super.dispose();
  }

  Future<bool?> _openCreateCustomIngredientDialog() {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => CreateCustomIngredientDialog(
        ingredientTypesService: _ingredientSvc,
        customIngredientTypesService: _customIngredientSvc,
      ),
    );
  }

  Future<void> _addIngredientFlow(List<IngredientType> catalog) async {
    IngredientType? selected;
    final picked = await showModalBottomSheet<IngredientType>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final TextEditingController search = TextEditingController();
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.viewInsetsOf(ctx).bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Adicionar ingrediente',
                  style: Theme.of(ctx)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Autocomplete<IngredientType>(
                  optionsBuilder: (text) {
                    final q = text.text.trim().toLowerCase();
                    if (q.isEmpty) return const Iterable<IngredientType>.empty();
                    return catalog.where((t) =>
                        t.namePt.toLowerCase().contains(q) ||
                        t.nameEn.toLowerCase().contains(q));
                  },
                  displayStringForOption: (o) => '${o.namePt} — ${o.nameEn} (${o.units})',
                  onSelected: (o) => selected = o,
                  fieldViewBuilder:
                      (context, controller, focusNode, onFieldSubmitted) {
                    search.addListener(() {});
                    return TextField(
                      controller: controller,
                      focusNode: focusNode,
                      decoration: const InputDecoration(
                        labelText: 'Procurar ingrediente (PT ou EN)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.search),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final ok = await _openCreateCustomIngredientDialog();
                    if (!ctx.mounted) return;
                    if (ok == true) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(content: Text('Ingrediente personalizado criado.')),
                      );
                    }
                  },
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Criar ingrediente personalizado'),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(selected),
                  child: const Text('Adicionar'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (picked == null) return;

    final amountController = TextEditingController();
    final unitController = TextEditingController(text: picked.units);
    final noteController = TextEditingController();

    final ing = await showDialog<RecipeIngredient>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(picked.namePt),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Quantidade (opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: unitController,
                  decoration: const InputDecoration(
                    labelText: 'Unidade (opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(
                    labelText: 'Nota (opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(null),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                final raw = amountController.text.trim().replaceAll(',', '.');
                final v = raw.isEmpty ? null : double.tryParse(raw);
                Navigator.of(ctx).pop(
                  RecipeIngredient(
                    ingredientTypeId: picked.id,
                    amount: (v != null && v > 0) ? v : null,
                    unit: unitController.text.trim().isEmpty
                        ? null
                        : unitController.text.trim(),
                    note: noteController.text.trim().isEmpty
                        ? null
                        : noteController.text.trim(),
                  ),
                );
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );

    amountController.dispose();
    unitController.dispose();
    noteController.dispose();

    if (ing == null) return;
    setState(() => _ingredients.add(ing));
  }

  String? _validate(List<IngredientType> catalog) {
    final t = _title.text.trim();
    if (t.isEmpty) return 'Indica um título.';
    if (!_difficultyValues.contains(_difficulty)) return 'Dificuldade inválida.';
    if (_estimatedTime.text.trim().isEmpty) return 'Indica o tempo estimado.';
    if (_portions < 1) return 'Indica porções válidas.';
    if (_ingredients.isEmpty) return 'Adiciona pelo menos 1 ingrediente.';
    final steps = _steps.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList();
    if (steps.isEmpty) return 'Adiciona pelo menos 1 passo.';

    final ids = catalog.map((e) => e.id).toSet();
    for (final ing in _ingredients) {
      if (!ids.contains(ing.ingredientTypeId)) {
        return 'Um ou mais ingredientes já não existem no catálogo. '
            'Cria o ingrediente personalizado e tenta novamente.';
      }
    }
    return null;
  }

  Future<void> _save(List<IngredientType> catalog) async {
    if (_saving) return;
    final uid = widget.userIdOverride ?? FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final error = _validate(catalog);
    if (error != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    setState(() => _saving = true);
    try {
      final steps =
          _steps.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList();

      final recipeJson = <String, dynamic>{
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        'difficulty': _difficulty,
        'estimatedTime': _estimatedTime.text.trim(),
        'portions': _portions,
        'ingredients': _ingredients.map((e) => e.toJson()).toList(),
        'steps': steps,
        ...?(_image.text.trim().isNotEmpty ? {'image': _image.text.trim()} : null),
      };

      if (widget.onSaveRecipe != null) {
        await widget.onSaveRecipe!(recipeJson);
      } else {
        if (_isEditing) {
          await _customRecipesSvc.updateCustomRecipe(
            recipeId: widget.initialRecipe!.id,
            patch: recipeJson,
          );
        } else {
          await _customRecipesSvc.addCustomRecipe(recipeJson: recipeJson);
        }
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  static const List<String> _difficultyValues = ['facil', 'medio', 'dificil'];

  @override
  Widget build(BuildContext context) {
    final uid = widget.userIdOverride ?? FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('Inicia sessão para criar receitas.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar receita' : 'Nova receita'),
      ),
      body: StreamBuilder<List<IngredientType>>(
        stream: widget.ingredientCatalogStream ??
            _ingredientSvc.watchIngredientTypes(userId: uid),
        builder: (context, snapshot) {
          final catalog = snapshot.data ?? _latestCatalog;
          if (snapshot.hasData) _latestCatalog = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _title,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _description,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _difficulty,
                      items: const [
                        DropdownMenuItem(value: 'facil', child: Text('Fácil')),
                        DropdownMenuItem(value: 'medio', child: Text('Médio')),
                        DropdownMenuItem(value: 'dificil', child: Text('Difícil')),
                      ],
                      onChanged: (v) => setState(() => _difficulty = v ?? 'medio'),
                      decoration: const InputDecoration(
                        labelText: 'Dificuldade',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _estimatedTime,
                      decoration: const InputDecoration(
                        labelText: 'Tempo estimado (ex.: 25 min)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _image,
                      decoration: const InputDecoration(
                        labelText: 'Imagem (url ou asset) (opcional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 120,
                    child: TextField(
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Porções',
                        border: OutlineInputBorder(),
                      ),
                      controller: TextEditingController(text: '$_portions'),
                      onChanged: (v) {
                        final n = int.tryParse(v.trim());
                        if (n == null) return;
                        setState(() => _portions = n < 1 ? 1 : n);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text(
                    'Ingredientes',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  FilledButton.tonalIcon(
                    onPressed: catalog.isEmpty ? null : () => _addIngredientFlow(catalog),
                    icon: const Icon(Icons.add),
                    label: const Text('Adicionar'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_ingredients.isEmpty)
                const Text('Ainda não adicionaste ingredientes.')
              else
                Card(
                  child: Column(
                    children: [
                      for (final ing in _ingredients)
                        ListTile(
                          title: Text(_labelForIngredient(ing, catalog)),
                          subtitle: Text(_subtitleForIngredient(ing)),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => setState(() => _ingredients.remove(ing)),
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text(
                    'Passos',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  FilledButton.tonalIcon(
                    onPressed: () => setState(() => _steps.add(TextEditingController())),
                    icon: const Icon(Icons.add),
                    label: const Text('Adicionar passo'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      for (var i = 0; i < _steps.length; i++) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 14),
                              child: Text('${i + 1}.'),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _steps[i],
                                minLines: 1,
                                maxLines: 4,
                                decoration: const InputDecoration(
                                  hintText: 'Descreve o passo...',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: _steps.length <= 1
                                  ? null
                                  : () {
                                      final c = _steps.removeAt(i);
                                      c.dispose();
                                      setState(() {});
                                    },
                            ),
                          ],
                        ),
                        if (i != _steps.length - 1) const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _saving ? null : () => _save(catalog),
                child: Text(
                  _saving
                      ? 'A guardar...'
                      : (_isEditing ? 'Guardar alterações' : 'Guardar receita'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _labelForIngredient(RecipeIngredient ing, List<IngredientType> catalog) {
    final t = catalog.where((e) => e.id == ing.ingredientTypeId).cast<IngredientType?>().firstOrNull;
    return t?.displayLabel ?? ing.ingredientTypeId;
  }

  String _subtitleForIngredient(RecipeIngredient ing) {
    final qty = (ing.amount == null)
        ? ''
        : ((ing.amount! % 1 == 0) ? ing.amount!.toInt().toString() : ing.amount!.toString());
    final u = ing.unit?.trim() ?? '';
    final note = ing.note?.trim() ?? '';
    final parts = <String>[];
    if (qty.isNotEmpty) parts.add(qty);
    if (u.isNotEmpty) parts.add(u);
    if (note.isNotEmpty) parts.add(note);
    return parts.isEmpty ? '—' : parts.join(' · ');
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

