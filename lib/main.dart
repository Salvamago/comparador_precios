import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ComparadorScreen(),
    ),
  );
}

class ComparadorScreen extends StatefulWidget {
  const ComparadorScreen({super.key});
  @override
  State<ComparadorScreen> createState() => _ComparadorScreenState();
}

class _ComparadorScreenState extends State<ComparadorScreen> {
  String _productTitle = "Apuntá al código de barras";
  String _productPrice = "";
  bool _buscando = false;

  Future<void> buscarPrecio(String barcode) async {
    if (_buscando) return;
    setState(() {
      _buscando = true;
      _productTitle = "Buscando en la web...";
      _productPrice = "";
    });

    try {
      final response = await http.get(
        Uri.parse('https://api.mercadolibre.com/sites/MLA/search?q=$barcode'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['results'] != null && data['results'].isNotEmpty) {
          final producto = data['results'][0];
          setState(() {
            _productTitle = producto['title'] ?? "Producto encontrado";
            _productPrice = "ARS ${producto['price']}";
          });
        } else {
          setState(() {
            _productTitle = "Código: $barcode";
            _productPrice = "No encontrado en la web";
          });
        }
      } else {
        setState(() => _productTitle = "Error en el servidor web");
      }
    } catch (e) {
      setState(() => _productTitle = "Sin conexión a internet");
    } finally {
      await Future.delayed(const Duration(seconds: 3));
      setState(() => _buscando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Comparador de Precios'),
        backgroundColor: Colors.blueGrey.shade800,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          MobileScanner(
            onDetect: (BarcodeCapture capture) {
              final barcodes = capture.barcodes;
              if (barcodes.isNotEmpty && !_buscando) {
                final String? code = barcodes.first.rawValue;
                if (code != null) {
                  buscarPrecio(code);
                }
              }
            },
          ),
          Center(
            child: Container(
              width: 250,
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.cyan, width: 3),
                borderRadius: BorderRadius.circular(16),
                color: Colors.black26,
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(20),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _productTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (_productPrice.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      _productPrice,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _productPrice.contains('ARS')
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                      ),
                    ),
                  ],
                  if (_buscando && _productPrice.isEmpty) ...[
                    const SizedBox(height: 15),
                    const LinearProgressIndicator(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
