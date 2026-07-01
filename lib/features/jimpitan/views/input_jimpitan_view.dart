import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../controllers/jimpitan_controller.dart';
import '../widgets/jimpitan_daily_summary_card.dart';
import '../widgets/jimpitan_status_card.dart';
import 'scan_qr_view.dart';

class InputJimpitanView extends StatefulWidget {
  const InputJimpitanView({super.key});

  @override
  State<InputJimpitanView> createState() => _InputJimpitanViewState();
}

class _InputJimpitanViewState extends State<InputJimpitanView> {
  final JimpitanController _controller = JimpitanController();
  final TextEditingController _kodeController = TextEditingController();
  final TextEditingController _nominalController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await _controller.loadDefaultNominal();
    await _controller.loadTodaySummary();

    if (!mounted) return;

    _nominalController.text = _controller.defaultNominal.round().toString();
  }

  @override
  void dispose() {
    _controller.dispose();
    _kodeController.dispose();
    _nominalController.dispose();
    super.dispose();
  }

  Future<void> _submitManual() async {
    final success = await _controller.recordManual(
      kodeWarga: _kodeController.text,
      nominalText: _nominalController.text,
    );

    if (success) {
      _kodeController.clear();
    }
  }

  Future<void> _openScanQr() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ScanQrView()),
    );

    await _controller.loadTodaySummary();
  }

  Future<void> _confirmCloseSession() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Akhiri Jimpitan Hari Ini?'),
          content: const Text(
            'Setelah sesi ditutup, input manual dan scan QR untuk hari ini '
            'akan ditolak oleh sistem.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Ya, Akhiri'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    final success = await _controller.closeTodaySession();

    if (!mounted) return;

    final message = success
        ? 'Sesi jimpitan hari ini berhasil ditutup.'
        : _controller.summaryErrorMessage ?? 'Gagal menutup sesi.';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildForm() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Input Manual',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 24,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Masukkan kode warga untuk mencatat jimpitan hari ini.',
            style: TextStyle(color: AppColors.body, fontSize: 14),
          ),
          const SizedBox(height: 24),
          AppTextField(
            controller: _kodeController,
            label: 'Kode Warga',
            hintText: 'Contoh: W001',
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _nominalController,
            label: 'Nominal',
            hintText: 'Contoh: 500',
          ),
          if (_controller.errorMessage != null) ...[
            const SizedBox(height: 16),
            Text(
              _controller.errorMessage!,
              style: const TextStyle(color: AppColors.danger, fontSize: 14),
            ),
          ],
          const SizedBox(height: 24),
          AppButton(
            label: 'Catat Jimpitan',
            isLoading: _controller.isLoading,
            onPressed: _submitManual,
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection() {
    if (_controller.todaySummary == null && _controller.isSummaryLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_controller.summaryErrorMessage != null &&
        _controller.todaySummary == null) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ringkasan belum dapat dimuat.',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _controller.summaryErrorMessage!,
              style: const TextStyle(color: AppColors.danger, fontSize: 14),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _controller.loadTodaySummary,
              icon: const Icon(Icons.refresh_outlined),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    final summary = _controller.todaySummary;
    if (summary == null) {
      return const SizedBox.shrink();
    }

    return JimpitanDailySummaryCard(
      summary: summary,
      isLoading: _controller.isSummaryLoading,
      onRefresh: _controller.loadTodaySummary,
      onCloseSession: _confirmCloseSession,
    );
  }

  Widget _buildInfoCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Aturan Pencatatan',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 12),
          Text(
            '• Kode warga harus aktif dan terdaftar.\n'
            '• Satu warga hanya bisa dicatat satu kali per hari.\n'
            '• Setelah sesi ditutup, input manual dan scan QR ditolak.\n'
            '• Setelah berhasil, transaksi otomatis masuk ke Buku Kas.',
            style: TextStyle(color: AppColors.body, fontSize: 14, height: 1.45),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.canvas,
          appBar: AppBar(title: const Text('Input Jimpitan')),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text(
                'Jimpitan Harian',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Catat, pantau, dan tutup sesi jimpitan harian.',
                style: TextStyle(color: AppColors.body, fontSize: 14),
              ),
              const SizedBox(height: 24),
              _buildSummarySection(),
              const SizedBox(height: 16),
              _buildForm(),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _openScanQr,
                  icon: const Icon(Icons.qr_code_scanner_outlined),
                  label: const Text('Scan QR Code Warga'),
                ),
              ),
              if (_controller.lastResult != null) ...[
                const SizedBox(height: 16),
                JimpitanStatusCard(result: _controller.lastResult!),
              ],
              const SizedBox(height: 16),
              _buildInfoCard(),
            ],
          ),
        );
      },
    );
  }
}