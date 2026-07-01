import 'package:flutter/material.dart';

import '../../../core/helpers/currency_helper.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../models/jimpitan_history_model.dart';

class JimpitanHistoryTile extends StatelessWidget {
  final JimpitanHistoryModel history;
  final bool showWargaDetail;

  const JimpitanHistoryTile({
    super.key,
    required this.history,
    this.showWargaDetail = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIcon(),
          const SizedBox(width: 14),
          Expanded(child: _buildContent()),
          const SizedBox(width: 12),
          _buildNominal(),
        ],
      ),
    );
  }

  Widget _buildIcon() {
    final icon = history.isQr
        ? Icons.qr_code_scanner_outlined
        : Icons.edit_note_outlined;

    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.18)),
      ),
      child: Icon(icon, color: AppColors.primary, size: 22),
    );
  }

  Widget _buildContent() {
    final nama = history.namaWarga?.trim().isNotEmpty == true
        ? history.namaWarga!
        : 'Nama warga tidak tersedia';

    final kode = history.kodeWarga?.trim().isNotEmpty == true
        ? history.kodeWarga!
        : '-';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          showWargaDetail ? nama : 'Jimpitan Harian',
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          showWargaDetail ? 'Kode $kode' : _formatDate(history.tanggal),
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
        ),
        if (showWargaDetail) ...[
          const SizedBox(height: 4),
          Text(
            _formatDate(history.tanggal),
            style: const TextStyle(color: AppColors.body, fontSize: 13),
          ),
        ],
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Badge(label: history.isQr ? 'Scan QR' : 'Manual'),
            _Badge(label: history.isClosed ? 'Closed' : 'Open'),
          ],
        ),
        if (history.petugasNama != null &&
            history.petugasNama!.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Petugas: ${history.petugasNama}',
            style: const TextStyle(
              color: AppColors.body,
              fontSize: 13,
              height: 1.35,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildNominal() {
    return Text(
      CurrencyHelper.rupiah(history.nominal),
      textAlign: TextAlign.right,
      style: const TextStyle(
        color: AppColors.success,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day-$month-${date.year}';
  }
}

class _Badge extends StatelessWidget {
  final String label;

  const _Badge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.body,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
