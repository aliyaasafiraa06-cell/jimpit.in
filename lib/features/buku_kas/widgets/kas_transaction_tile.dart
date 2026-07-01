import 'package:flutter/material.dart';

import '../../../core/helpers/currency_helper.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../models/kas_transaction_model.dart';

class KasTransactionTile extends StatelessWidget {
  final KasTransactionModel transaction;

  const KasTransactionTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final color = transaction.isPemasukan
        ? AppColors.success
        : AppColors.danger;

    final icon = transaction.isPemasukan
        ? Icons.arrow_downward_rounded
        : Icons.arrow_upward_rounded;

    final sign = transaction.isPemasukan ? '+' : '-';

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIcon(icon, color),
          const SizedBox(width: 14),
          Expanded(child: _buildContent()),
          const SizedBox(width: 12),
          Text(
            '$sign ${CurrencyHelper.rupiah(transaction.nominal)}',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIcon(IconData icon, Color color) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          transaction.kategori,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _formatDate(transaction.tanggal),
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
        ),
        if (transaction.deskripsi != null &&
            transaction.deskripsi!.trim().isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            transaction.deskripsi!,
            style: const TextStyle(
              color: AppColors.body,
              fontSize: 13,
              height: 1.35,
            ),
          ),
        ],
        const SizedBox(height: 8),
        _buildSourceBadge(),
      ],
    );
  }

  Widget _buildSourceBadge() {
    final label = transaction.isJimpitan ? 'Jimpitan' : 'Manual';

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

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day-$month-${date.year}';
  }
}
