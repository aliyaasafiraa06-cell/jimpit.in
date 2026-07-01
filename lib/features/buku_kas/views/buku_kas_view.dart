import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../controllers/kas_controller.dart';
import '../widgets/kas_month_summary_card.dart';
import '../widgets/kas_transaction_tile.dart';
import 'transaksi_form_view.dart';

class BukuKasView extends StatefulWidget {
  final String role;

  const BukuKasView({super.key, required this.role});

  @override
  State<BukuKasView> createState() => _BukuKasViewState();
}

class _BukuKasViewState extends State<BukuKasView> {
  final KasController _controller = KasController();

  bool get _isWarga => widget.role == AppConstants.roleWarga;

  @override
  void initState() {
    super.initState();
    _controller.loadTransactions();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openForm() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TransaksiFormView(controller: _controller),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaksi berhasil disimpan.')),
      );
    }
  }

  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Buku Kas',
          style: TextStyle(
            color: AppColors.ink,
            fontSize: 28,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Pantau pemasukan dan pengeluaran kas lingkungan.',
          style: TextStyle(color: AppColors.body, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildFilterCard() {
    final currentYear = DateTime.now().year;
    final years = List.generate(6, (index) => currentYear - 3 + index);

    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<int>(
              value: _controller.selectedBulan,
              decoration: const InputDecoration(labelText: 'Bulan'),
              items: List.generate(12, (index) {
                final month = index + 1;

                return DropdownMenuItem(
                  value: month,
                  child: Text(_monthName(month)),
                );
              }),
              onChanged: (value) {
                if (value == null) return;

                _controller.changeFilter(
                  bulan: value,
                  tahun: _controller.selectedTahun,
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<int>(
              value: _controller.selectedTahun,
              decoration: const InputDecoration(labelText: 'Tahun'),
              items: years.map((year) {
                return DropdownMenuItem(
                  value: year,
                  child: Text(year.toString()),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;

                _controller.changeFilter(
                  bulan: _controller.selectedBulan,
                  tahun: value,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionContent() {
    if (_controller.isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_controller.errorMessage != null) {
      return AppCard(
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: AppColors.danger, size: 34),
            const SizedBox(height: 12),
            Text(
              _controller.errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.danger, fontSize: 14),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _controller.refresh,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (_controller.transactions.isEmpty) {
      return const AppCard(
        child: Column(
          children: [
            Icon(Icons.receipt_long_outlined, color: AppColors.muted, size: 42),
            SizedBox(height: 12),
            Text(
              'Belum ada transaksi pada periode ini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.body, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return Column(
      children: _controller.transactions.map((transaction) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: KasTransactionTile(transaction: transaction),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.canvas,
          appBar: AppBar(
            title: const Text('Buku Kas'),
            actions: [
              IconButton(
                onPressed: _controller.refresh,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          floatingActionButton: _isWarga
              ? null
              : FloatingActionButton.extended(
                  onPressed: _openForm,
                  icon: const Icon(Icons.add),
                  label: const Text('Transaksi'),
                ),
          body: RefreshIndicator(
            onRefresh: _controller.refresh,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                _buildFilterCard(),
                const SizedBox(height: 16),
                KasMonthSummaryCard(summary: _controller.summary),
                const SizedBox(height: 24),
                const Text(
                  'Daftar Transaksi',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                _buildTransactionContent(),
                const SizedBox(height: 72),
              ],
            ),
          ),
        );
      },
    );
  }

  String _monthName(int month) {
    const names = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return names[month - 1];
  }
}
