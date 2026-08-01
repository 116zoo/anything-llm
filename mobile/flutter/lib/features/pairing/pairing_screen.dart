import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class PairingScreen extends StatefulWidget {
  const PairingScreen({super.key, required this.onSubmit});

  final void Function(String url, String deviceName) onSubmit;

  @override
  State<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends State<PairingScreen> {
  final _urlController = TextEditingController();
  final _nameController = TextEditingController(text: 'iPhone');
  bool _scannerVisible = false;
  bool _submittedScan = false;

  @override
  void dispose() {
    _urlController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _submit(String url) {
    widget.onSubmit(url.trim(), _nameController.text.trim());
  }

  void _handleQr(BarcodeCapture capture) {
    if (_submittedScan) return;
    String? value;
    for (final barcode in capture.barcodes) {
      final rawValue = barcode.rawValue;
      if (rawValue != null && rawValue.isNotEmpty) {
        value = rawValue;
        break;
      }
    }
    if (value == null) return;
    _submittedScan = true;
    _urlController.text = value;
    setState(() => _scannerVisible = false);
    _submit(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pair AnythingLLM')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _urlController,
            decoration: const InputDecoration(labelText: 'Connection URL'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Device name'),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => _submit(_urlController.text),
                  child: const Text('Connect'),
                ),
              ),
              const SizedBox(width: 12),
              IconButton.filledTonal(
                tooltip: 'Scan QR code',
                onPressed: () {
                  setState(() {
                    _submittedScan = false;
                    _scannerVisible = !_scannerVisible;
                  });
                },
                icon: const Icon(Icons.qr_code_scanner),
              ),
            ],
          ),
          if (_scannerVisible) ...[
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: MobileScanner(onDetect: _handleQr),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
