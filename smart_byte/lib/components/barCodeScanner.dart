import 'package:flutter/material.dart';
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';
import 'package:openfoodfacts/openfoodfacts.dart';

import '../utils/expiry_suggestion.dart';
import '../widgets/expiry_picker_sheet.dart';
import '../models/ingredient_type.dart';
import '../utils/ingredient_type_matcher.dart';
import '../services/ingredient_types_service.dart';

class BarCode extends StatefulWidget {
  const BarCode({
    super.key,
    required this.ingredientTypesService,
    this.onAddToMyFoods,
  });

  final IngredientTypesService ingredientTypesService;

  /// Só é chamado quando existe [ingredientType] correspondente ao produto OFF.
  final void Function(
    IngredientType ingredientType,
    String? brand,
    String expiryDate,
    int quantity,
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

  final TextEditingController _manualInputController = TextEditingController();

  Future<void> _scanBarcode() async {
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
    });
    _fetchProductInfo(barcode);
  }

  String _formatExpiry(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final suggestedDays =
        suggestExpiryDaysForIngredientType(_matchedIngredient) ?? 7;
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

      final ProductResultV3 result = await OpenFoodAPIClient.getProductV3(configuration);

      if (result.status == ProductResultV3.statusSuccess) {
        final p = result.product;
        IngredientType? ing;
        if (p != null) {
          final catalog = await widget.ingredientTypesService.loadBundledCatalog();
          ing = matchIngredientTypeFromProduct(p, catalog);
        }
        if (!mounted) return;
        setState(() {
          _product = p;
          _matchedIngredient = ing;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Product not found';
          _isLoading = false;
        });
      }
    } catch (e) {
      String errorMessage = 'An unexpected error occurred.';
      final eStr = e.toString();
      if (eStr.contains('SocketException') || eStr.contains('Failed host lookup')) {
        errorMessage = 'No internet connection.';
      } else if (eStr.contains('TimeoutException')) {
        errorMessage = 'Connection timed out.';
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
    super.dispose();
  }

  bool get _canAddToPantry => _matchedIngredient != null;

  @override
  Widget build(BuildContext context) {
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
            if (_errorMessage != null)
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            if (_product != null) ...[
              if (_matchedIngredient != null) ...[
                Text(
                  'Ingrediente: ${_matchedIngredient!.namePt} (${_matchedIngredient!.nameEn})',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
              ] else ...[
                Text(
                  'Não encontrámos um tipo de ingrediente na lista para este produto.\n'
                  'Usa o separador Pesquisar para adicionar manualmente.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.orange.shade800, fontSize: 13),
                ),
                const SizedBox(height: 8),
              ],
              if (_product!.productName != null && _product!.productName!.isNotEmpty)
                Text(
                  'Name: ${_product!.productName}',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                )
              else
                const TextField(
                  decoration: InputDecoration(
                    labelText: 'Product name not found. Enter name:',
                    border: OutlineInputBorder(),
                  ),
                ),
              const SizedBox(height: 8),
              if (_product!.brands != null && _product!.brands!.isNotEmpty)
                Text('Brand: ${_product!.brands}', textAlign: TextAlign.center)
              else
                const TextField(
                  decoration: InputDecoration(
                    labelText: 'Brand not found. Enter brand:',
                    border: OutlineInputBorder(),
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                _product!.expirationDate != null && _product!.expirationDate!.isNotEmpty
                    ? 'Data de validade (API): ${_product!.expirationDate}'
                    : _userPickedExpiry != null
                        ? 'Data de validade: ${_formatExpiry(_userPickedExpiry!)}'
                        : 'Data de validade: não disponível na API',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontStyle: _product!.expirationDate == null && _userPickedExpiry == null
                      ? FontStyle.italic
                      : FontStyle.normal,
                  color: _product!.expirationDate == null && _userPickedExpiry == null
                      ? Colors.grey
                      : null,
                ),
              ),
              if (_product!.expirationDate == null || _product!.expirationDate!.isEmpty) ...[
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  onPressed: _pickExpiryDate,
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: Text(_userPickedExpiry == null ? 'Definir data de validade' : 'Alterar data'),
                ),
              ],
              const SizedBox(height: 15),
              if (_product!.imageFrontUrl != null)
                Center(child: Image.network(_product!.imageFrontUrl!, height: 200))
              else
                const Text(
                  'No image available',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),
              const SizedBox(height: 20),
              if (widget.onAddToMyFoods != null)
                ElevatedButton.icon(
                  onPressed: _adding || !_canAddToPantry
                      ? null
                      : () async {
                          setState(() => _adding = true);
                          try {
                            final expiry = _product!.expirationDate != null &&
                                    _product!.expirationDate!.isNotEmpty
                                ? _product!.expirationDate!
                                : _userPickedExpiry != null
                                    ? _formatExpiry(_userPickedExpiry!)
                                    : '';
                            if (expiry.isEmpty) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Define a data de validade para adicionar.'),
                                  ),
                                );
                              }
                              return;
                            }
                            widget.onAddToMyFoods!(
                              _matchedIngredient!,
                              _product!.brands,
                              expiry,
                              _quantity,
                              _scanResult,
                              _product!.imageFrontUrl,
                              _product!.toJson(),
                            );
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Alimento adicionado aos teus.')),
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
                  label: Text(_adding ? 'A adicionar...' : 'Adicionar aos meus alimentos'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    textStyle: const TextStyle(fontSize: 16),
                  ),
                ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('Quantidade: $_quantity', style: const TextStyle(fontWeight: FontWeight.w600)),
                  IconButton(
                    onPressed: () => setState(() => _quantity++),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
