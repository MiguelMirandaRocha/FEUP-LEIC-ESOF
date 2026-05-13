import 'package:flutter/material.dart';
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';
import 'package:openfoodfacts/openfoodfacts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';

import '../utils/expiry_suggestion.dart';
import '../widgets/expiry_picker_sheet.dart';
import '../models/ingredient_type.dart';
import '../utils/ingredient_type_matcher.dart';
import '../services/ingredient_types_service.dart';
import '../services/barcode_api_service.dart';

class BarCode extends StatefulWidget {
  const BarCode({
    super.key,
    required this.ingredientTypesService,
    this.barcodeApiService = const BarcodeApiService(),
    this.onAddToMyFoods,
    this.onEnterManually,
  });

  final IngredientTypesService ingredientTypesService;
  final BarcodeApiService barcodeApiService;
  final VoidCallback? onEnterManually;

  final Future<void> Function(
    IngredientType ingredientType,
    String? brand,
    String expiryDate,
    int quantity,
    double? amount,
    String? barcode,
    String? imageUrl,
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
  Future<void> _scanBarcode() async {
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
      _processBarcode(res);
    }
  } catch (e) {
    setState(() {
      _errorMessage = 'Erro ao abrir a câmara.';
    });
  }
}

  void _processBarcode(String barcode) {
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
    _fetchProductInfo(barcode);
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

  Future<void> _fetchProductInfo(String barcode) async {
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
          final catalog = await widget.ingredientTypesService.loadBundledCatalog();
          ing = matchIngredientTypeFromProduct(p, catalog);      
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
    final bool isDateInPast = _userPickedExpiry != null && _userPickedExpiry!.isBefore(today);
    
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: _scanBarcode,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Open Scanner'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _manualInputController,
                    decoration: const InputDecoration(
                      labelText: 'Or enter barcode manually',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onSubmitted: (val) {
                      if (val.isNotEmpty) _processBarcode(val);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    if (_manualInputController.text.isNotEmpty) {
                      _processBarcode(_manualInputController.text);
                    }
                  },
                  child: const Text('Search'),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Text(
              'Scan Result: $_scanResult',
              style: const TextStyle(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            if (_isLoading) const Center(child: CircularProgressIndicator()),
            if (_errorMessage != null) ...[
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
              if (_errorMessage == 'Unrecognized Barcode' && widget.onEnterManually != null) ...[
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: widget.onEnterManually,
                  child: const Text('Enter item Manually'),
                ),
              ],
            ],
            if (_product != null) ...[
              if (_matchedIngredient == null) ...[
                Card(
                  color: Colors.orange.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 40),
                        const SizedBox(height: 12),
                        const Text(
                          'Produto reconhecido, mas...',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Não encontrámos um tipo de ingrediente correspondente para "${_product!.productName ?? 'este produto'}".',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: _resetForm,
                          child: const Text('Tentar outro produto'),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                // Confirmation Card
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
                                  Text(
                                    _matchedIngredient!.nameEn,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _matchedIngredient!.namePt,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (_matchedIngredient!.nameEn.isNotEmpty && _matchedIngredient!.nameEn != _matchedIngredient!.namePt)
                                    Text(
                                      _matchedIngredient!.nameEn,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  Text(
                                    'Unidade: ${_matchedIngredient!.units}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade600,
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
                                      _product!.imageFrontUrl,
                                      _product!.toJson(),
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
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}