import 'package:flutter/material.dart';
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';
import 'package:openfoodfacts/openfoodfacts.dart' hide User;
import 'package:permission_handler/permission_handler.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';

import '../utils/expiry_suggestion.dart';
import '../widgets/expiry_picker_sheet.dart';
import '../models/ingredient_type.dart';
import '../models/ingredient_tag.dart';
import '../utils/ingredient_type_matcher.dart';
import '../services/ingredient_types_service.dart';
import '../services/barcode_api_service.dart';
import '../services/recipes_service.dart';
import '../services/scheduled_meals_service.dart';
import '../services/user_foods_service.dart';
import '../services/user_custom_ingredient_types_service.dart';
import '../theme/app_theme.dart';
import '../widgets/next_expiring_foods_home_card.dart';
import '../widgets/next_scheduled_meal_home_card.dart';

class BarCode extends StatefulWidget {
  const BarCode({
    super.key,
    required this.ingredientTypesService,
    this.customIngredientTypesService,
    this.barcodeApiService = const BarcodeApiService(),
    this.onAddToMyFoods,
    this.onEnterManually,
    this.onOpenCalendarTab,
    this.onOpenPantryTab,
    this.userFoodsService,
    this.scheduledMealsService,
    this.recipesService,
    this.firebaseAuth,
  });

  final IngredientTypesService ingredientTypesService;
  final UserCustomIngredientTypesService? customIngredientTypesService;
  final BarcodeApiService barcodeApiService;
  final VoidCallback? onEnterManually;
  /// Switches to the calendar tab when the user taps “next meal” (home screen).
  final VoidCallback? onOpenCalendarTab;
  /// Switches to the pantry tab when the user taps expiring foods summary (home screen).
  final VoidCallback? onOpenPantryTab;
  final UserFoodsService? userFoodsService;
  /// When null, [NextScheduledMealHomeCard] uses default Firebase services.
  final ScheduledMealsService? scheduledMealsService;
  final RecipesService? recipesService;
  final FirebaseAuth? firebaseAuth;

  final Future<void> Function(
    IngredientType ingredientType,
    String? brand,
    String expiryDate,
    int quantity,
    double? amount,
    String? barcode,
    Map<String, dynamic>? sourceProductData,
  )? onAddToMyFoods;

  @override
  State<BarCode> createState() => _BarCodeState();
}

class _BarCodeState extends State<BarCode> {
  String _scanResult = 'Unknown';
  Product? _product;
  String? _errorMessage;
  bool _isLoading = false;
  bool _adding = false;
  DateTime? _userPickedExpiry;
  IngredientType? _matchedIngredient;
  int _quantity = 1;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _ingredientSearchController = TextEditingController();
  final TextEditingController _barcodeEntryController = TextEditingController();
  final FocusNode _ingredientSearchFocus = FocusNode();
  final FocusNode _barcodeEntryFocus = FocusNode();

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Permission necessary'),
        content: const Text(
          'You need to give permission to the camara to use this feature\n\n'
          'You can manually grant it in the Settings ',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _ingredientSearchFocus.requestFocus();
              });
            },
            child: const Text('Add manually'),
          ),
        ],
      ),
    );
  }
  Future<bool> _handleCameraPermission() async {
  final status = await Permission.camera.status;

  if (status.isGranted) return true;

  if (status.isDenied) {
    final result = await Permission.camera.request();
    return result.isGranted;
  }

  if (status.isPermanentlyDenied) {
    _showPermissionDialog();
    return false;
  }

  return false;
}
  Iterable<IngredientType> _filterOptions(String query, List<IngredientType> all) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const Iterable<IngredientType>.empty();
    return all.where(
      (t) =>
          t.namePt.toLowerCase().contains(q) || t.nameEn.toLowerCase().contains(q),
    );
  }

  void _clearSelection() {
    setState(() {
      _matchedIngredient = null;
      _userPickedExpiry = null;
      _quantity = 1;
    });
  }

  Future<void> _scanBarcode(List<IngredientType> catalog) async {
  //final status = await Permission.camera.status;
  //print('Camera permission status: $status');
  final hasPermission = await _handleCameraPermission();

  if (!hasPermission) return;

  try {
    String? res = await SimpleBarcodeScanner.scanBarcode(
      context,
      barcodeAppBar: const BarcodeAppBar(
        appBarTitle: 'Scan Barcode',
        centerTitle: false,
        enableBackButton: true,
        backButtonIcon: Icon(Icons.arrow_back_ios),
      ),
      isShowFlashIcon: true,
      delayMillis: 2000,
      cameraFace: CameraFace.back,
    );

    if (res != null && res != '-1') {
      _processBarcode(res, catalog);
    }
  } catch (e) {
    setState(() {
      _errorMessage = 'Erro ao abrir a câmara.';
    });
  }
}

  void _processBarcode(String barcode, List<IngredientType> catalog) {
    setState(() {
      _scanResult = barcode;
      _isLoading = true;
      _product = null;
      _errorMessage = null;
      _userPickedExpiry = null;
      _matchedIngredient = null;
      _quantity = 1;
      _amountController.clear();
      _brandController.clear();
      _ingredientSearchController.clear();
    });
    _fetchProductInfo(barcode, catalog);
  }

  void _resetForm() {
    setState(() {
      _product = null;
      _matchedIngredient = null;
      _userPickedExpiry = null;
      _quantity = 1;
      _amountController.clear();
      _brandController.clear();
      _errorMessage = null;
      _ingredientSearchController.clear();
      _barcodeEntryController.clear();
      _scanResult = 'Unknown';
    });
  }

  Future<void> _openCreateCustomDialog() async {
    final svc = widget.customIngredientTypesService;
    if (svc == null) return;

    final uid = (widget.firebaseAuth ?? FirebaseAuth.instance).currentUser?.uid;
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

  String _formatExpiry(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _pickExpiryDate() async {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  
  final suggestedDays = suggestExpiryDaysForIngredientType(_matchedIngredient) ?? 7;
      
  final DateTime? picked = await showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    builder: (context) => ExpiryPickerSheet(
      now: now,
      suggestedDays: suggestedDays,
      formatExpiry: _formatExpiry,
    ),
  );


  if (picked != null) {
    if (!mounted) return;
    setState(() {
      _userPickedExpiry = picked;
    });

    if (picked.isBefore(today)) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      final cs = Theme.of(context).colorScheme;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Aviso: A data selecionada já passou!',
            style: TextStyle(color: cs.onTertiaryContainer),
          ),
          backgroundColor: cs.tertiaryContainer,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

  Future<void> _fetchProductInfo(String barcode, List<IngredientType> catalog) async {
    try {
      OpenFoodAPIConfiguration.userAgent = UserAgent(
        name: 'Smart Byte',
        system: 'Flutter Device',
      );

      final ProductQueryConfiguration configuration = ProductQueryConfiguration(
        barcode,
        language: OpenFoodFactsLanguage.PORTUGUESE,
        fields: [ProductField.ALL],
        version: ProductQueryVersion.v3,
      );

      final ProductResultV3 result = await widget.barcodeApiService.getProduct(
        barcode,
        configuration: configuration,
      );

      if (result.status == ProductResultV3.statusSuccess) {
        final p = result.product;
        IngredientType? ing;
        DateTime? defaultExpiry;
        if (p != null) {
          final activeCatalog = catalog.isNotEmpty
              ? catalog
              : await widget.ingredientTypesService.loadBundledCatalog();
          ing = matchIngredientTypeFromProduct(p, activeCatalog);      
          final suggestedDays = suggestExpiryDaysForIngredientType(ing) ?? 7;
          defaultExpiry = DateTime.now().add(Duration(days: suggestedDays));
        }
        if (!mounted) return;
        setState(() {
          _product = p;
          _matchedIngredient = ing;
          _userPickedExpiry = defaultExpiry;
          _isLoading = false;

          if (p != null) {
            _brandController.text = (p.brands ?? '').trim();
            if (ing != null) {
              _ingredientSearchController.text =
                  '${ing.namePt} — ${ing.nameEn} (${ing.units})';
            } else {
              _ingredientSearchController.text = (p.productName ?? '').trim();
            }

            // Pre-fill expiry suggestion if no API date provided
            if (p.expirationDate == null || p.expirationDate!.isEmpty) {
              if (ing != null) {
                final suggestedDays = suggestExpiryDaysForIngredientType(ing);
                if (suggestedDays != null) {
                  _userPickedExpiry = DateTime.now().add(Duration(days: suggestedDays));
                }
              }
            }
          } else {
            _ingredientSearchController.clear();
          }
        });
        _prefillAmountFromProduct();
      } else {
        setState(() {
          _errorMessage = 'Código de barras não reconhecido';
          _isLoading = false;
        });
      }
    } catch (e) {
      String errorMessage = 'Ocorreu um erro inesperado.';
      final eStr = e.toString();
      if (eStr.contains('SocketException') || eStr.contains('Failed host lookup')) {
        errorMessage = 'Sem ligação à internet.';
      } else if (eStr.contains('TimeoutException')) {
        errorMessage = 'Erro de ligação.';
      } else if (eStr.contains('FormatException')) {
        errorMessage = 'Dados inválidos.';
      }

      setState(() {
        _errorMessage = errorMessage;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _ingredientSearchFocus.dispose();
    _barcodeEntryFocus.dispose();
    _ingredientSearchController.dispose();
    _barcodeEntryController.dispose();
    _amountController.dispose();
    _brandController.dispose();
    super.dispose();
  }

  bool get _canAddToPantry => _matchedIngredient != null && _userPickedExpiry != null;

  bool get _hasResolvedExpiry {
    final api = _product?.expirationDate?.trim();
    if (api != null && api.isNotEmpty) return true;
    return _userPickedExpiry != null;
  }

  String _resolvedExpiryForSubmit() {
    final api = _product?.expirationDate?.trim();
    if (api != null && api.isNotEmpty) return api;
    return _formatExpiry(_userPickedExpiry!);
  }

  String get _expiryDisplayLabel {
    final api = _product?.expirationDate?.trim();
    if (api != null && api.isNotEmpty) return api;
    if (_userPickedExpiry != null) return _formatExpiry(_userPickedExpiry!);
    return 'Definir validade';
  }

  double? _parseAmount() {
    final raw = _amountController.text.trim();
    if (raw.isEmpty) return null;
    final normalized = raw.replaceAll(',', '.');
    final v = double.tryParse(normalized);
    if (v == null || v <= 0) return null;
    return v;
  }

  void _prefillAmountFromProduct() {
    final p = _product;
    final ing = _matchedIngredient;
    if (p == null || ing == null) return;
    if (_amountController.text.trim().isNotEmpty) return;

    final raw = (p.quantity ?? '').toString().trim();
    if (raw.isEmpty) return;

    final m = RegExp(r'^\s*([\d.,]+)\s*([a-zA-Z]+)\s*$').firstMatch(raw);
    if (m == null) return;

    final value = double.tryParse(m.group(1)!.replaceAll(',', '.'));
    if (value == null || value <= 0) return;

    final offUnit = m.group(2)!.toLowerCase();
    final targetUnit = ing.units.trim().toLowerCase();

    double converted = value;
    final normalizedOff = offUnit == 'lt' ? 'l' : offUnit;
    if (normalizedOff == targetUnit) {
      // ok
    } else if (normalizedOff == 'kg' && targetUnit == 'g') {
      converted = value * 1000;
    } else if (normalizedOff == 'g' && targetUnit == 'kg') {
      converted = value / 1000;
    } else if (normalizedOff == 'l' && targetUnit == 'ml') {
      converted = value * 1000;
    } else if (normalizedOff == 'ml' && targetUnit == 'l') {
      converted = value / 1000;
    } else {
      return;
    }

    _amountController.text = converted.toString().replaceFirst(RegExp(r'\.0+$'), '');
  }

  Widget _buildIngredientNameSearch(BuildContext context, List<IngredientType> catalog) {
    final cs = Theme.of(context).colorScheme;
    final opts = _filterOptions(_ingredientSearchController.text, catalog).take(40).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('ingredient_search_field'),
          controller: _ingredientSearchController,
          focusNode: _ingredientSearchFocus,
          readOnly: _matchedIngredient != null,
          onChanged: (_) {
            if (_matchedIngredient != null) return;
            setState(() {});
          },
          decoration: InputDecoration(
            labelText: 'Nome do ingrediente',
            hintText: 'Pesquisa na base de dados (PT ou EN)',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _matchedIngredient != null
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    tooltip: 'Limpar seleção',
                    onPressed: () {
                      setState(() {
                        _clearSelection();
                        _ingredientSearchController.clear();
                        if (_product != null) {
                          _ingredientSearchController.text =
                              (_product!.productName ?? '').trim();
                        }
                      });
                    },
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
          ),
        ),
        if (_matchedIngredient == null &&
            _ingredientSearchController.text.trim().isNotEmpty &&
            !_isLoading &&
            opts.isNotEmpty) ...[
          const SizedBox(height: 6),
          Material(
            elevation: 1,
            borderRadius: BorderRadius.circular(AppRadii.sm),
            color: cs.surfaceContainerLow,
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: ListView.builder(
                shrinkWrap: true,
                physics: const ClampingScrollPhysics(),
                itemCount: opts.length,
                itemBuilder: (context, index) {
                  final opt = opts[index];
                  return ListTile(
                    title: Text(opt.namePt),
                    subtitle: Text(
                      '${opt.nameEn} · ${opt.units}'
                      '${opt.isCustom ? ' · personalizado' : ''}',
                    ),
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      setState(() {
                        _matchedIngredient = opt;
                        final suggestedDays =
                            suggestExpiryDaysForIngredientType(opt) ?? 7;
                        _userPickedExpiry =
                            DateTime.now().add(Duration(days: suggestedDays));
                        _ingredientSearchController.text =
                            '${opt.namePt} — ${opt.nameEn} (${opt.units})';
                      });
                      _prefillAmountFromProduct();
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildScanHeroTile(BuildContext context, List<IngredientType> catalog) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.primaryContainer,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _scanBarcode(catalog),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.qr_code_scanner_rounded, size: 40, color: cs.onPrimaryContainer),
              const SizedBox(height: 8),
              Text(
                'Ler código de barras',
                textAlign: TextAlign.start,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  height: 1.15,
                  color: cs.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Abre a câmara',
                textAlign: TextAlign.start,
                style: TextStyle(
                  fontSize: 12,
                  color: cs.onPrimaryContainer.withValues(alpha: 0.82),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomIngredientTile(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.tertiaryContainer,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _openCreateCustomDialog,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.tune, size: 34, color: cs.onTertiaryContainer),
              const SizedBox(height: 8),
              Text(
                'Customizado',
                textAlign: TextAlign.start,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  height: 1.15,
                  color: cs.onTertiaryContainer,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Novo ingrediente',
                textAlign: TextAlign.start,
                style: TextStyle(
                  fontSize: 12,
                  color: cs.onTertiaryContainer.withValues(alpha: 0.88),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBarcodeLookupBar(BuildContext context, List<IngredientType> catalog) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadii.md),
      clipBehavior: Clip.antiAlias,
      child: TextField(
        key: const ValueKey('barcode_entry_field'),
        controller: _barcodeEntryController,
        focusNode: _barcodeEntryFocus,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.transparent,
          isDense: true,
          labelText: 'Código de barras',
          hintText: 'Escreve o número e consulta (Open Food Facts)',
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          prefixIcon: const Icon(Icons.numbers_outlined),
          suffixIcon: IconButton(
            key: const ValueKey('barcode_lookup_submit'),
            tooltip: 'Consultar',
            icon: const Icon(Icons.arrow_forward),
            onPressed: () {
              final c = _barcodeEntryController.text.trim();
              if (c.isNotEmpty) _processBarcode(c, catalog);
            },
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        ),
        keyboardType: TextInputType.text,
        textInputAction: TextInputAction.search,
        onSubmitted: (v) {
          final c = v.trim();
          if (c.isNotEmpty) _processBarcode(c, catalog);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: (widget.firebaseAuth ?? FirebaseAuth.instance).authStateChanges(),
      builder: (context, authSnap) {
        final uid = authSnap.data?.uid;
        return StreamBuilder<List<IngredientType>>(
          stream: widget.ingredientTypesService.watchIngredientTypes(userId: uid),
          builder: (context, snapshot) {
            final catalog = snapshot.data ?? const [];
            
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 16, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 20, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildIngredientNameSearch(context, catalog),
                            const SizedBox(height: 16),
                            AnimatedOpacity(
                              opacity: catalog.isEmpty ? 0.55 : 1,
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOut,
                              child: IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      flex: 11,
                                      child: _buildScanHeroTile(context, catalog),
                                    ),
                                    if (widget.customIngredientTypesService != null) ...[
                                      const SizedBox(width: 14),
                                      Expanded(
                                        flex: 9,
                                        child: _buildCustomIngredientTile(context),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildBarcodeLookupBar(context, catalog),
                    const SizedBox(height: 20),
                    NextScheduledMealHomeCard(
                      mealsService: widget.scheduledMealsService,
                      recipesService: widget.recipesService,
                      firebaseAuth: widget.firebaseAuth ?? FirebaseAuth.instance,
                      onOpenCalendar: widget.onOpenCalendarTab,
                    ),
                    const SizedBox(height: 12),
                    NextExpiringFoodsHomeCard(
                      firebaseAuth: widget.firebaseAuth ?? FirebaseAuth.instance,
                      userFoodsService: widget.userFoodsService,
                      onOpenPantry: widget.onOpenPantryTab,
                    ),
                    const SizedBox(height: 8),
                    if (_isLoading)
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(left: 4, top: 4, bottom: 4),
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    if (_errorMessage != null) ...[
                      Text(
                        _errorMessage!,
                        style: TextStyle(color: Theme.of(context).colorScheme.error),
                        textAlign: TextAlign.start,
                      ),
                    ],
                    if (_matchedIngredient != null || (_product != null && !_isLoading)) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _product != null && _matchedIngredient == null
                                          ? 'Código reconhecido'
                                          : 'Detalhes para a despensa',
                                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: _resetForm,
                                    icon: Icon(Icons.close, color: Theme.of(context).colorScheme.onSurfaceVariant),
                                    tooltip: 'Limpar',
                                  ),
                                ],
                              ),
                              if (_product != null) ...[
                                const SizedBox(height: 8),
                                if ((_product!.productName ?? '').trim().isNotEmpty)
                                  Text(
                                    _product!.productName!.trim(),
                                    style: Theme.of(context).textTheme.bodyLarge,
                                  ),
                                if ((_product!.brands ?? '').trim().isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      'Marca (produto): ${_product!.brands}',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                if (_matchedIngredient == null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'Escolhe o ingrediente na pesquisa no topo ou ajusta o texto para filtrar.',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          fontStyle: FontStyle.italic,
                                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ],
                              const SizedBox(height: 12),
                              if (_matchedIngredient != null) ...[
                                Text(
                                  'Unidade: ${_matchedIngredient!.units}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const Divider(height: 32),
                                
                                // Brand
                                TextField(
                                  controller: _brandController,
                                  decoration: const InputDecoration(
                                    labelText: 'Marca',
                                    prefixIcon: Icon(Icons.branding_watermark_outlined),
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Package Size & Quantity Row
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Package Size (Amount)
                                    Expanded(
                                      flex: 3,
                                      child: TextField(
                                        controller: _amountController,
                                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                        decoration: InputDecoration(
                                          labelText: 'Qtd. na embalagem',
                                          hintText: 'Ex: 250',
                                          suffixText: _matchedIngredient!.units,
                                          border: const OutlineInputBorder(),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    // Number of Units (Quantity)
                                    Expanded(
                                      flex: 2,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          const Text(
                                            'Unidades',
                                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                          ),
                                          FittedBox(
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                IconButton(
                                                  padding: EdgeInsets.zero,
                                                  constraints: const BoxConstraints(),
                                                  onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                                                  icon: const Icon(Icons.remove_circle_outline, size: 20),
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                                  child: Text(
                                                    '$_quantity',
                                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                                  ),
                                                ),
                                                IconButton(
                                                  padding: EdgeInsets.zero,
                                                  constraints: const BoxConstraints(),
                                                  onPressed: () => setState(() => _quantity++),
                                                  icon: const Icon(Icons.add_circle_outline, size: 20),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                // Expiry Date
                                InkWell(
                                  onTap: _pickExpiryDate,
                                  child: InputDecorator(
                                    decoration: const InputDecoration(
                                      labelText: 'Validade',
                                      prefixIcon: Icon(Icons.calendar_today_outlined),
                                      border: OutlineInputBorder(),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _expiryDisplayLabel,
                                            style: TextStyle(
                                              color: !_hasResolvedExpiry
                                                  ? Theme.of(context).colorScheme.error
                                                  : null,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const Icon(Icons.arrow_drop_down),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 24),

                                ElevatedButton(
                                  onPressed: (_adding ||
                                          widget.onAddToMyFoods == null ||
                                          !_canAddToPantry ||
                                          !_hasResolvedExpiry)
                                      ? null
                                      : () async {
                                          final now = DateTime.now();
                                           final nowOnlyDate = DateTime(now.year, now.month, now.day);
                                           final pickedOnlyDate = _userPickedExpiry != null
                                               ? DateTime(_userPickedExpiry!.year, _userPickedExpiry!.month, _userPickedExpiry!.day)
                                               : null;

                                           if (pickedOnlyDate != null && pickedOnlyDate.isBefore(nowOnlyDate)) {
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
                                            final expiry = _resolvedExpiryForSubmit();
                                            final String? barcodeOut =
                                                (_product?.barcode != null &&
                                                        _product!.barcode!.trim().isNotEmpty)
                                                    ? _product!.barcode
                                                    : (_scanResult != 'Unknown' && _scanResult.isNotEmpty
                                                        ? _scanResult
                                                        : null);
                                            await widget.onAddToMyFoods!(
                                              _matchedIngredient!,
                                              _brandController.text,
                                              expiry,
                                              _quantity,
                                              _parseAmount(),
                                              barcodeOut,
                                              _product != null ? _product!.toJson() : null,
                                            );
                                            if (mounted) {
                                              final s = AppSemantics.of(context);
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    _quantity > 1 ? 'Itens adicionados!' : 'Item adicionado!',
                                                    style: TextStyle(color: s.onSuccess),
                                                  ),
                                                  backgroundColor: s.success,
                                                  behavior: SnackBarBehavior.floating,
                                                ),
                                              );
                                              _resetForm();
                                            }
                                          } catch (e) {
                                            if (mounted) {
                                              final cs = Theme.of(context).colorScheme;
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Erro ao adicionar produto: $e',
                                                    style: TextStyle(color: cs.onError),
                                                  ),
                                                  backgroundColor: cs.error,
                                                  behavior: SnackBarBehavior.floating,
                                                ),
                                              );
                                            }
                                          } finally {
                                            if (mounted) setState(() => _adding = false);
                                          }
                                        },
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(AppRadii.md),
                                    ),
                                  ),
                                  child: _adding
                                      ? SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Theme.of(context).colorScheme.onPrimary,
                                          ),
                                        )
                                      : const Text(
                                          'Adicionar à despensa',
                                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        ),
                                ),
                              ],
                            ],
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
  String? _submitError;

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

    setState(() {
      _saving = true;
      _submitError = null;
    });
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
      setState(() => _submitError = e.toString());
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
              if (_submitError != null) ...[
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Theme.of(context).colorScheme.onErrorContainer),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _submitError!.replaceAll('Bad state: ', ''),
                          style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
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
                  labelText: 'URL da imagem (opcional)',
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