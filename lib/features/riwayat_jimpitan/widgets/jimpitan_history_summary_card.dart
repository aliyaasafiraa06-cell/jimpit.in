import 'package:flutter/material.dart';

import '../../../core/helpers/currency_helper.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';

class JimpitanHistorySummaryCard extends StatelessWidget {
  final int totalCatatan;
  final double totalNominal;
  final int totalQr;
  final int totalManual;

  const JimpitanHistorySummaryCard({
    super.key,
    required this.totalCatatan,
    required this.totalNominal,
    required this.totalQr,
    required this.totalManual,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Riwayat',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          _buildNominalCard(),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SummaryItem(
                  title: 'Total Catatan',
                  value: totalCatatan.toString(),
                  icon: Icons.list_alt_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryItem(
                  title: 'Scan QR',
                  value: totalQr.toString(),
                  icon: Icons.qr_code_scanner_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _SummaryItem(
            title: 'Input Manual',
            value: totalManual.toString(),
            icon: Icons.edit_note_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildNominalCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Nominal Jimpitan',
            style: TextStyle(color: AppColors.onPrimary, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            CurrencyHelper.rupiah(totalNominal),
            style: const TextStyle(
              color: AppColors.onPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _SummaryItem({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: AppColors.body, fontSize: 13),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 17,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
