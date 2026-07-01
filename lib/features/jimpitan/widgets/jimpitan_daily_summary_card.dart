import 'package:flutter/material.dart';

import '../../../core/helpers/currency_helper.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../models/jimpitan_summary_model.dart';

class JimpitanDailySummaryCard extends StatelessWidget {
  final JimpitanSummaryModel summary;
  final bool isLoading;
  final VoidCallback? onRefresh;
  final VoidCallback? onCloseSession;

  const JimpitanDailySummaryCard({
    super.key,
    required this.summary,
    this.isLoading = false,
    this.onRefresh,
    this.onCloseSession,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          _buildGrid(),
          const SizedBox(height: 20),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ringkasan Hari Ini',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tanggal ${summary.tanggal}',
                style: const TextStyle(
                  color: AppColors.body,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        _StatusBadge(isClosed: summary.isClosed),
      ],
    );
  }

  Widget _buildGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryItem(
                label: 'Warga Aktif',
                value: summary.totalWargaAktif.toString(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryItem(
                label: 'Sudah Tercatat',
                value: summary.totalTercatat.toString(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _SummaryItem(
                label: 'Belum Tercatat',
                value: summary.totalBelumTercatat.toString(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryItem(
                label: 'Total Nominal',
                value: CurrencyHelper.rupiah(summary.totalNominal),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFooter() {
    if (summary.isClosed) {
      return const Text(
        'Sesi hari ini sudah ditutup. Input manual dan scan QR akan ditolak.',
        style: TextStyle(color: AppColors.body, fontSize: 14, height: 1.4),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 48,
          child: ElevatedButton(
            onPressed: isLoading ? null : onCloseSession,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.onPrimary,
                    ),
                  )
                : const Text('Akhiri Jimpitan Hari Ini'),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: isLoading ? null : onRefresh,
          icon: const Icon(Icons.refresh_outlined),
          label: const Text('Muat Ulang Ringkasan'),
        ),
      ],
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.body, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isClosed;

  const _StatusBadge({required this.isClosed});

  @override
  Widget build(BuildContext context) {
    final color = isClosed ? AppColors.danger : AppColors.success;
    final text = isClosed ? 'CLOSED' : 'OPEN';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}