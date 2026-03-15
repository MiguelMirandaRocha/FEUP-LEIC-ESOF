import 'package:flutter/material.dart';
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';
import 'package:openfoodfacts/openfoodfacts.dart';

class BarCode extends StatefulWidget {
  const BarCode({super.key});

  @override
  State<BarCode> createState() => _BarCodeState();
}

class _BarCodeState extends State<BarCode> {
  String _scanResult = 'Unknown';
  Product? _product;
  String? _errorMessage;
  bool _isLoading = false;
  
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
    });
    _fetchProductInfo(barcode);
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
        fields: [
          ProductField.NAME,
          ProductField.BRANDS,
          ProductField.IMAGE_FRONT_URL,
        ],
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
              const SizedBox(height: 15),
              if (_product!.brands != null && _product!.brands!.isNotEmpty)
                Text('Brand: ${_product!.brands}', textAlign: TextAlign.center,)
              else
                const TextField(
                  decoration: InputDecoration(
                    labelText: 'Brand not found. Enter brand:',
                    border: OutlineInputBorder(),
                  ),
                ),
              const SizedBox(height: 15),
              if (_product!.imageFrontUrl != null)
                Center(child: Image.network(_product!.imageFrontUrl!, height: 200))
              else
                const Text('No image available', textAlign: TextAlign.center, style: TextStyle(fontStyle: FontStyle.italic)),
            ]
          ],
        ),
      ),
    );
  }
}