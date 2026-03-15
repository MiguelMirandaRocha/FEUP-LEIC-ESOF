import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';
import 'package:http/http.dart' as http;

class BarCode extends StatefulWidget {
  const BarCode({super.key});

  @override
  State<BarCode> createState() => _BarCodeState();
}

class _BarCodeState extends State<BarCode> {
  String _scanResult = 'Unknown';
  Map<String, dynamic>? _productInfo;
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
      _productInfo = null;
    });
    _fetchProductInfo(barcode);
  }

  Future<void> _fetchProductInfo(String barcode) async {
    try {
      final url = Uri.parse('https://world.openfoodfacts.org/api/v2/product/$barcode.json');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 1) {
          setState(() {
            _productInfo = data['product'];
            _isLoading = false;
          });
        } else {
          setState(() {
            _productInfo = {'error': 'Product not found'};
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _productInfo = {'error': 'Failed to fetch data'};
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _productInfo = {'error': 'Error: $e'};
        _isLoading = false;
      });
    }
  }

  String? _getProductName() {
    if (_productInfo == null) return null;
    return _productInfo!['product_name'] ??
        _productInfo!['product_name_pt'] ??
        _productInfo!['product_name_en'] ??
        _productInfo!['generic_name'] ??
        _productInfo!['generic_name_pt'] ??
        'Unknown Name';
  }

  String? _getProductBrand() {
    if (_productInfo == null) return null;
    return _productInfo!['brands'] ??
        _productInfo!['brand_owner'] ??
        (_productInfo!['brands_tags'] != null && (_productInfo!['brands_tags'] as List).isNotEmpty 
            ? _productInfo!['brands_tags'][0].toString().replaceAll('en:', '') 
            : 'Unknown Brand');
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
            if (_productInfo != null) ...[
              if (_productInfo!.containsKey('error'))
                Text(_productInfo!['error'], style: const TextStyle(color: Colors.red), textAlign: TextAlign.center)
              else ...[
                if (_getProductName() != null)
                  Text('Name: ${_getProductName()}', 
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: 5),
                if (_getProductBrand() != null)
                  Text('Brand: ${_getProductBrand()}', textAlign: TextAlign.center,),
                const SizedBox(height: 15),
                if (_productInfo!['image_url'] != null)
                  Center(child: Image.network(_productInfo!['image_url'], height: 200)),
              ]
            ]
          ],
        ),
      ),
    );
  }
}