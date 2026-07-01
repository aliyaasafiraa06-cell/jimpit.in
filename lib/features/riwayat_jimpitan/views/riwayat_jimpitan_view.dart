import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_card.dart';
import '../controllers/riwayat_jimpitan_controller.dart';
import '../widgets/jimpitan_history_summary_card.dart';
import '../widgets/jimpitan_history_tile.dart';

class RiwayatJimpitanView extends StatefulWidget {
  final String role;

  const RiwayatJimpitanView({super.key, required this.role});

  @override
  State<RiwayatJimpitanView> createState() => _RiwayatJimpitanViewState();
}

class _RiwayatJimpitanViewState extends State<RiwayatJimpitanView> {
  final RiwayatJimpitanController _controller = RiwayatJimpitanController();

  bool get _isWarga => widget.role == AppConstants.roleWarga;

  @override
  void initState() {
    super.initState();
    _controller.loadHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isWarga ? 'Riwayat Jimpitan Saya' : 'Riwayat Jimpitan',
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 28,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _isWarga
              ? 'Lihat riwayat jimpitan pribadi berdasarkan bulan.'
              : 'Lihat seluruh riwayat jimpitan warga berdasarkan bulan.',
          style: const TextStyle(color: AppColors.body, fontSize: 14),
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

  Widget _buildHistoryContent() {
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

    if (_controller.histories.isEmpty) {
      return const AppCard(
        child: Column(
          children: [
            Icon(Icons.history_outlined, color: AppColors.muted, size: 42),
            SizedBox(height: 12),
            Text(
              'Belum ada riwayat jimpitan pada periode ini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.body, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return Column(
      children: _controller.histories.map((history) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: JimpitanHistoryTile(
            history: history,
            showWargaDetail: !_isWarga,
          ),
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
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: BrandedAppBarTitle(title: _isWarga ? 'Riwayat Saya' : 'Riwayat Jimpitan'),
            actions: [
              IconButton(
                onPressed: _controller.refresh,
                icon: const Icon(Icons.refresh),
              ),
            ],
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
                JimpitanHistorySummaryCard(
                  totalCatatan: _controller.totalCatatan,
                  totalNominal: _controller.totalNominal,
                  totalQr: _controller.totalQr,
                  totalManual: _controller.totalManual,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Daftar Riwayat',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                _buildHistoryContent(),
                const SizedBox(height: 48),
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
