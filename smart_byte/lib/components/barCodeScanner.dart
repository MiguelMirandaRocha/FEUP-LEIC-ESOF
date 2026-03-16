import 'package:flutter/material.dart';
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';
import 'package:openfoodfacts/openfoodfacts.dart';

import '../utils/expiry_suggestion.dart';

class BarCode extends StatefulWidget {
  const BarCode({super.key, this.onAddToMyFoods});

  /// Called when the user taps "Adicionar aos meus alimentos". Passes barcode, product and optional expiry (from API or user-picked).
  final void Function(String barcode, Product product, String? expiryDate)? onAddToMyFoods;

  @override
  State<BarCode> createState() => _BarCodeState();
}

class _BarCodeState extends State<BarCode> {
  String _scanResult = 'Unknown';
  Product? _product;
  String? _errorMessage;
  bool _isLoading = false;
  bool _adding = false;
  /// Data de validade escolhida pelo utilizador (quando a API não devolve).
  DateTime? _userPickedExpiry;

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
    });
    _fetchProductInfo(barcode);
  }

  String _formatExpiry(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final suggestedDays = suggestExpiryDays(_product);
    final DateTime? picked = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ExpiryPickerSheet(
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
        setState(() {
          _product = result.product;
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
                textStyle: const TextStyle(fontSize: 18)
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
            Text('Scan Result: $_scanResult', style: const TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            if (_isLoading) const Center(child: CircularProgressIndicator()),
            if (_errorMessage != null)
              Text(_errorMessage!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
            if (_product != null) ...[
              if (_product!.productName != null && _product!.productName!.isNotEmpty)
                Text('Name: ${_product!.productName}',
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
                  fontStyle: _product!.expirationDate == null && _userPickedExpiry == null ? FontStyle.italic : FontStyle.normal,
                  color: _product!.expirationDate == null && _userPickedExpiry == null ? Colors.grey : null,
                ),
              ),
              if (_product!.expirationDate == null || _product!.expirationDate!.isEmpty) ...[
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  onPressed: _pickExpiryDate,
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: Text(_userPickedExpiry == null ? 'Definir data de validade (opcional)' : 'Alterar data'),
                ),
              ],
              const SizedBox(height: 15),
              if (_product!.imageFrontUrl != null)
                Center(child: Image.network(_product!.imageFrontUrl!, height: 200))
              else
                const Text('No image available', textAlign: TextAlign.center, style: TextStyle(fontStyle: FontStyle.italic)),
              const SizedBox(height: 20),
              if (widget.onAddToMyFoods != null)
                ElevatedButton.icon(
                  onPressed: _adding
                      ? null
                      : () async {
                          setState(() => _adding = true);
                          try {
                            final expiry = _product!.expirationDate != null && _product!.expirationDate!.isNotEmpty
                                ? _product!.expirationDate
                                : _userPickedExpiry != null
                                    ? _formatExpiry(_userPickedExpiry!)
                                    : null;
                            widget.onAddToMyFoods!(_scanResult, _product!, expiry);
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
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.add_circle_outline),
                  label: Text(_adding ? 'A adicionar...' : 'Adicionar aos meus alimentos'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    textStyle: const TextStyle(fontSize: 16),
                  ),
                ),
            ]
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet with quick expiry macros and optional product-based suggestion.
class _ExpiryPickerSheet extends StatelessWidget {
  const _ExpiryPickerSheet({
    required this.now,
    required this.suggestedDays,
    required this.formatExpiry,
  });

  final DateTime now;
  final int? suggestedDays;
  final String Function(DateTime) formatExpiry;

  static const List<({String label, int days, IconData icon})> _macros = [
    (label: '1 semana', days: 7, icon: Icons.today),
    (label: '2 semanas', days: 14, icon: Icons.date_range),
    (label: '1 mês', days: 30, icon: Icons.calendar_month),
    (label: '3 meses', days: 90, icon: Icons.event),
    (label: '6 meses', days: 180, icon: Icons.calendar_today),
  ];

  Future<void> _openCalendar(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: suggestedDays != null ? now.add(Duration(days: suggestedDays!)) : now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 3)),
      helpText: 'Data de validade',
    );
    if (context.mounted && picked != null) Navigator.of(context).pop(picked);
  }

  @override
  Widget build(BuildContext context) {
    final suggestedDate = suggestedDays != null ? now.add(Duration(days: suggestedDays!)) : null;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Data de validade',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (suggestedDate != null) ...[
              Text(
                'Sugerido para este produto:',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
              ),
              const SizedBox(height: 6),
              Material(
                color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(suggestedDate),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Icon(Icons.auto_awesome, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Daqui ${_daysToLabel(suggestedDays!)}',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              Text(formatExpiry(suggestedDate), style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
            Text(
              'Ou escolhe um prazo:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final m in _macros)
                  FilterChip(
                    avatar: Icon(m.icon, size: 20, color: Theme.of(context).colorScheme.primary),
                    label: Text(m.label),
                    onSelected: (_) => Navigator.of(context).pop(now.add(Duration(days: m.days))),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => _openCalendar(context),
              icon: const Icon(Icons.edit_calendar),
              label: const Text('Escolher outra data'),
            ),
          ],
        ),
      ),
    );
  }

  String _daysToLabel(int days) {
    if (days == 7) return '1 semana';
    if (days == 14) return '2 semanas';
    if (days == 21) return '3 semanas';
    if (days == 30 || days == 45) return '1 mês';
    if (days == 60) return '2 meses';
    if (days == 90) return '3 meses';
    if (days == 180) return '6 meses';
    if (days >= 365) return '1 ano';
    return '$days dias';
  }
}