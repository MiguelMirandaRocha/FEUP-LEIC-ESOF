import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/ingredient_types_service.dart';
import '../services/user_custom_ingredient_types_service.dart';

const int kOtherTagId = 9;

class CreateCustomIngredientDialog extends StatefulWidget {
  const CreateCustomIngredientDialog({
    super.key,
    required this.ingredientTypesService,
    required this.customIngredientTypesService,
  });

  final IngredientTypesService ingredientTypesService;
  final UserCustomIngredientTypesService customIngredientTypesService;

  @override
  State<CreateCustomIngredientDialog> createState() =>
      _CreateCustomIngredientDialogState();
}

class _CreateCustomIngredientDialogState extends State<CreateCustomIngredientDialog> {
  final TextEditingController _pt = TextEditingController();
  final TextEditingController _en = TextEditingController();
  final TextEditingController _units = TextEditingController(text: 'g');
  final TextEditingController _image = TextEditingController();

  bool _saving = false;

  @override
  void dispose() {
    _pt.dispose();
    _en.dispose();
    _units.dispose();
    _image.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inicia sessão para criar ingredientes personalizados.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final full = await widget.ingredientTypesService
          .loadCatalogForCustomIngredientUniqueness(uid);

      await widget.customIngredientTypesService.addCustomIngredientType(
        fullCatalog: full,
        namePt: _pt.text,
        nameEn: _en.text,
        tagId: kOtherTagId,
        units: _units.text,
        imageUrl: _image.text.trim().isEmpty ? null : _image.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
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
    return AlertDialog(
      title: const Text('Novo ingrediente personalizado'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _pt,
              decoration: const InputDecoration(
                labelText: 'Nome (PT)',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _en,
              decoration: const InputDecoration(
                labelText: 'Nome (EN)',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _units,
              decoration: const InputDecoration(
                labelText: 'Unidades (ex.: g, ml, un)',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _image,
              decoration: const InputDecoration(
                labelText:
                    'Imagem — URL ou asset (ex.: assets/…/foto.png) (opcional)',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.done,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'A guardar...' : 'Guardar'),
        ),
      ],
    );
  }
}
