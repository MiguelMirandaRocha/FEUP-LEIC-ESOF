import 'package:flutter/material.dart';
import 'components/barCodeScanner.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Byte',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Scanner Test'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        body: const BarCode(),
      )
    );
  }
}
