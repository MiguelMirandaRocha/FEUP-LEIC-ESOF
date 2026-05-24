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
import '../services/user_custom_ingredient_types_service.dart';

class BarCode extends StatefulWidget {
  const BarCode({
    super.key,
    required this.ingredientTypesService,
    this.customIngredientTypesService,
    this.barcodeApiService = const BarcodeApiService(),
    this.onAddToMyFoods,
    this.onEnterManually,
    this.firebaseAuth,
  });

  final IngredientTypesService ingredientTypesService;
  final UserCustomIngredientTypesService? customIngredientTypesService;
  final BarcodeApiService barcodeApiService;
  final VoidCallback? onEnterManually;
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
  final TextEditingController _manualInputController = TextEditingController();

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
              _focusManualInput();
            },
            child: const Text('Add manually'),
          ),
        ],
      ),
    );
  }
  void _focusManualInput() {
    FocusScope.of(context).unfocus();

    //havia some coisa que alguém estava a fazer de mudar onde é que se adicionava or something
    //se não suponho que isto n tem de fazer mais nada já que a parte de adicionar está ali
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
      _userPickedExpiry = null;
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
    });
  }

  void _enterItemManually() {
    setState(() {
      _scanResult = 'Manual';
      _product = Product()
        ..barcode = ''
        ..productName = ''
        ..brands = ''
        ..expirationDate = '';
      _matchedIngredient = null;
      _errorMessage = null;
      _isLoading = false;
      _brandController.clear();
      _amountController.clear();
      _quantity = 1;
      _userPickedExpiry = null;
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aviso: A data selecionada já passou!'),
          backgroundColor: Colors.orange,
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
            
            // Pre-fill expiry suggestion if no API date provided
            if (p.expirationDate == null || p.expirationDate!.isEmpty) {
              if (ing != null) {
                final suggestedDays = suggestExpiryDaysForIngredientType(ing);
                if (suggestedDays != null) {
                  _userPickedExpiry = DateTime.now().add(Duration(days: suggestedDays));
                }
              }
            }
          }
        });
        _prefillAmountFromProduct();
      } else {
        setState(() {
          _errorMessage = 'Unrecognized Barcode';
          _isLoading = false;
        });
      }
    } catch (e) {
      String errorMessage = 'An unexpected error occurred.';
      final eStr = e.toString();
      if (eStr.contains('SocketException') || eStr.contains('Failed host lookup')) {
        errorMessage = 'No internet connection.';
      } else if (eStr.contains('TimeoutException')) {
        errorMessage = 'Connection Error';
      } else if (eStr.contains('FormatException')) {
        errorMessage = 'Invalid data received.';
      }

      setState(() {
        _errorMessage = errorMessage;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _manualInputController.dispose();
    _amountController.dispose();
    _brandController.dispose();
    super.dispose();
  }

  bool get _canAddToPantry => _matchedIngredient != null && _userPickedExpiry != null;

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

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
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
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          children: [
                            // Main Scanner Button
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: () => _scanBarcode(catalog),
                                icon: const Icon(Icons.qr_code_scanner, size: 28),
                                label: const Text('Scan Barcode'),
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 20),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            
                            // Manual Input Row
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _manualInputController,
                                    decoration: InputDecoration(
                                      labelText: 'Enter barcode',
                                      prefixIcon: const Icon(Icons.numbers),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                                    ),
                                    keyboardType: TextInputType.number,
                                    onSubmitted: (val) {
                                      if (val.isNotEmpty) _processBarcode(val, catalog);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                FilledButton.tonal(
                                  onPressed: () {
                                    if (_manualInputController.text.isNotEmpty) {
                                      _processBarcode(_manualInputController.text, catalog);
                                    }
                                  },
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: const Text('Search', style: TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16.0),
                              child: Row(
                                children: [
                                  Expanded(child: Divider()),
                                  Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                                    child: Text('OR', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                                  ),
                                  Expanded(child: Divider()),
                                ],
                              ),
                            ),
                            
                            // Manual Item Entry
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: _enterItemManually,
                                icon: const Icon(Icons.edit_note),
                                label: const Text('Enter item manually without barcode'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_scanResult != 'Unknown' && _scanResult != 'Manual') ...[
                      Text(
                        'Scanned: $_scanResult',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).primaryColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (_isLoading) const Center(child: CircularProgressIndicator()),
                    if (_errorMessage != null) ...[
                      Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    if (_product != null) ...[
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Review Product',
                                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: Theme.of(context).primaryColor,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: _resetForm,
                                    icon: const Icon(Icons.close, color: Colors.grey),
                                    tooltip: 'Dismiss',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              if (widget.customIngredientTypesService != null) ...[
                                OutlinedButton.icon(
                                  onPressed: _openCreateCustomDialog,
                                  icon: const Icon(Icons.add_circle_outline),
                                  label: const Text('Criar ingrediente personalizado'),
                                ),
                                const SizedBox(height: 12),
                              ],
                              
                              // Autocomplete ingredient name field
                              Autocomplete<IngredientType>(
                                key: ValueKey(_product?.barcode ?? 'none'),
                                initialValue: TextEditingValue(
                                  text: _matchedIngredient != null
                                      ? '${_matchedIngredient!.namePt} — ${_matchedIngredient!.nameEn} (${_matchedIngredient!.units})'
                                      : '',
                                ),
                                optionsBuilder: (text) => _filterOptions(text.text, catalog),
                                displayStringForOption: (o) => '${o.namePt} — ${o.nameEn} (${o.units})',
                                onSelected: (selection) {
                                  setState(() {
                                    _matchedIngredient = selection;
                                    final suggestedDays = suggestExpiryDaysForIngredientType(selection) ?? 7;
                                    _userPickedExpiry = DateTime.now().add(Duration(days: suggestedDays));
                                  });
                                  FocusScope.of(context).unfocus();
                                },
                                fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                                  return TextField(
                                    controller: controller,
                                    focusNode: focusNode,
                                    readOnly: _matchedIngredient != null,
                                    decoration: InputDecoration(
                                      labelText: 'Nome do Ingrediente',
                                      hintText: 'Ex: leite, rice, iogurte',
                                      prefixIcon: const Icon(Icons.search),
                                      border: const OutlineInputBorder(),
                                      suffixIcon: IconButton(
                                        icon: Icon(_matchedIngredient == null ? Icons.clear : Icons.edit),
                                        onPressed: () {
                                          if (_matchedIngredient != null) {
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
                              const SizedBox(height: 16),
                              if (_matchedIngredient != null) ...[
                                Text(
                                  'Unidade: ${_matchedIngredient!.units}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                const Divider(height: 32),
                                
                                // Brand
                                TextField(
                                  controller: _brandController,
                                  decoration: const InputDecoration(
                                    labelText: 'Brand',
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
                                          labelText: 'Package Size',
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
                                            'Units',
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
                                            _product!.expirationDate != null && _product!.expirationDate!.isNotEmpty
                                                ? _product!.expirationDate!
                                                : _userPickedExpiry != null
                                                    ? _formatExpiry(_userPickedExpiry!)
                                                    : 'Definir validade',
                                            style: TextStyle(
                                              color: (_product!.expirationDate == null || _product!.expirationDate!.isEmpty) && _userPickedExpiry == null
                                                  ? Colors.red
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
                                          ((_product!.expirationDate == null || _product!.expirationDate!.isEmpty) && _userPickedExpiry == null))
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
                                            final expiry = _product!.expirationDate != null && _product!.expirationDate!.isNotEmpty
                                                ? _product!.expirationDate!
                                                : _formatExpiry(_userPickedExpiry!);
                                            await widget.onAddToMyFoods!(
                                              _matchedIngredient!,
                                              _brandController.text,
                                              expiry,
                                              _quantity,
                                              _parseAmount(),
                                              _scanResult,
                                              _product != null ? _product!.toJson() : null,
                                            );
                                            if (mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(content: Text(_quantity > 1 ? 'Itens adicionados!' : 'Item adicionado!')),
                                              );
                                              _resetForm();
                                            }
                                          } catch (e) {
                                            if (mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(content: Text('Error adding product: $e')),
                                              );
                                            }
                                          } finally {
                                            if (mounted) setState(() => _adding = false);
                                          }
                                        },
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: _adding
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                        )
                                      : const Text(
                                          'Add to Pantry',
                                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        ),
                                ),
                              ] else ...[
                                const SizedBox(height: 12),
                                const Text(
                                  'Por favor, selecione um ingrediente para continuar.',
                                  style: TextStyle(color: Colors.red, fontStyle: FontStyle.italic),
                                ),
                              ],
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