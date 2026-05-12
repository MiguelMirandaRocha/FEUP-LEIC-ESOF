import 'package:flutter/material.dart';
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';
import 'package:openfoodfacts/openfoodfacts.dart';
import 'package:permission_handler/permission_handler.dart';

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
    });
    _fetchProductInfo(barcode);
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
        });
        if (p != null) {
          _brandController.text = (p.brands ?? '').trim();
        }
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
                Text(
                  'Não encontrámos um tipo de ingrediente na lista para este produto.\n'
                  'Usa o separador Pesquisar para adicionar manualmente.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.orange.shade800, fontSize: 13),
                ),
                const SizedBox(height: 8),
              ] else ...[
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
                                    _matchedIngredient!.namePt,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    _matchedIngredient!.nameEn,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Unidade: ${_matchedIngredient!.units}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(() {
                                _product = null;
                                _matchedIngredient = null;
                                _userPickedExpiry = null;
                                _quantity = 1;
                                _amountController.clear();
                                _brandController.clear();
                              }),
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
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: 'Quantidade (opcional)',
                            hintText: 'Ex: 250',
                            border: const OutlineInputBorder(),
                            suffixText: _matchedIngredient!.units,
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
                        if (_product!.expirationDate != null &&
                            _product!.expirationDate!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Dica da API: ${_product!.expirationDate}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                                fontStyle: FontStyle.italic,
                              ),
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
                          onPressed: (_adding ||
                                  widget.onAddToMyFoods == null ||
                                  !_canAddToPantry ||
                                  _userPickedExpiry == null)
                              ? null
                              : () async {
                                  setState(() => _adding = true);
                                  try {
                                    final expiry = _formatExpiry(_userPickedExpiry!);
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
                                      setState(() {
                                        _product = null;
                                        _matchedIngredient = null;
                                        _userPickedExpiry = null;
                                        _quantity = 1;
                                        _amountController.clear();
                                      });
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Erro ao adicionar: $e')),
                                      );
                                    }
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
                          label: Text(
                            _adding ? 'A adicionar...' : 'Adicionar aos meus alimentos',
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