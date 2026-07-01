import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_card.dart';
import '../controllers/jimpitan_controller.dart';
import '../widgets/jimpitan_status_card.dart';

class ScanQrView extends StatefulWidget {
  const ScanQrView({super.key});

  @override
  State<ScanQrView> createState() => _ScanQrViewState();
}

class _ScanQrViewState extends State<ScanQrView> {
  final JimpitanController _controller = JimpitanController();
  final MobileScannerController _scannerController = MobileScannerController();
  final TextEditingController _nominalController = TextEditingController();

  bool _isProcessingQr = false;
  String? _lastQrData;

  @override
  void initState() {
    super.initState();
    _loadDefaultNominal();
  }

  Future<void> _loadDefaultNominal() async {
    await _controller.loadDefaultNominal();

    if (!mounted) return;

    _nominalController.text = _controller.defaultNominal.round().toString();
  }

  @override
  void dispose() {
    _scannerController.dispose();
    _controller.dispose();
    _nominalController.dispose();
    super.dispose();
  }

  Future<void> _handleDetect(BarcodeCapture capture) async {
    if (_isProcessingQr || _controller.isLoading) {
      return;
    }

    final barcode = capture.barcodes.isEmpty ? null : capture.barcodes.first;
    final rawValue = barcode?.rawValue;

    if (rawValue == null || rawValue.trim().isEmpty) {
      return;
    }

    _isProcessingQr = true;
    _lastQrData = rawValue;

    await _scannerController.stop();

    final success = await _controller.recordQr(
      qrData: rawValue,
      nominalText: _nominalController.text,
    );

    if (!mounted) return;

    setState(() {
      _isProcessingQr = false;
    });

    if (!success) {
      await _showErrorDialog();
      await _scannerController.start();
    }
  }

  Future<void> _showErrorDialog() async {
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Scan Gagal'),
          content: Text(
            _controller.errorMessage ?? 'QR Code tidak dapat diproses.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Coba Lagi'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _scanAgain() async {
    setState(() {
      _lastQrData = null;
    });

    _controller.lastResult = null;
    _controller.errorMessage = null;

    await _scannerController.start();

    if (!mounted) return;
    setState(() {});
  }

  Widget _buildScannerArea() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 320,
        width: double.infinity,
        child: Stack(
          children: [
            MobileScanner(
              controller: _scannerController,
              onDetect: _handleDetect,
            ),
            Center(
              child: Container(
                width: 230,
                height: 230,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.onPrimary, width: 3),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Arahkan kamera ke QR Code warga.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.onPrimary, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNominalCard() {
    return AppCard(
      child: TextField(
        controller: _nominalController,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Nominal Jimpitan',
          hintText: 'Contoh: 500',
        ),
      ),
    );
  }

  Widget _buildResultSection() {
    if (_controller.lastResult == null) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        JimpitanStatusCard(result: _controller.lastResult!),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: _scanAgain,
            icon: const Icon(Icons.qr_code_scanner_outlined),
            label: const Text('Scan Lagi'),
          ),
        ),
      ],
    );
  }

  Widget _buildLastQrInfo() {
    if (_lastQrData == null) {
      return const SizedBox.shrink();
    }

    return Text(
      'QR terbaca: $_lastQrData',
      textAlign: TextAlign.center,
      style: const TextStyle(color: AppColors.body, fontSize: 13),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const BrandedAppBarTitle(title: 'Scan QR Jimpitan'),
            actions: [
              IconButton(
                onPressed: () => _scannerController.toggleTorch(),
                icon: const Icon(Icons.flashlight_on_outlined),
              ),
              IconButton(
                onPressed: () => _scannerController.switchCamera(),
                icon: const Icon(Icons.cameraswitch_outlined),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text(
                'Scan QR Code Warga',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Scan QR warga untuk mencatat jimpitan hari ini secara otomatis.',
                style: TextStyle(color: AppColors.body, fontSize: 14),
              ),
              const SizedBox(height: 24),
              _buildNominalCard(),
              const SizedBox(height: 16),
              if (_controller.lastResult == null) _buildScannerArea(),
              if (_controller.isLoading) ...[
                const SizedBox(height: 16),
                const Center(child: CircularProgressIndicator()),
              ],
              const SizedBox(height: 16),
              _buildLastQrInfo(),
              _buildResultSection(),
            ],
          ),
        );
      },
    );
  }
}
