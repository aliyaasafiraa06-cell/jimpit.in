import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/warga_model.dart';

class WargaListTile extends StatelessWidget {
  final WargaModel warga;
  final bool canManage;
  final VoidCallback? onEdit;
  final VoidCallback? onNonaktifkan;
  final VoidCallback onQrCode;

  const WargaListTile({
    super.key,
    required this.warga,
    required this.onQrCode,
    this.canManage = true,
    this.onEdit,
    this.onNonaktifkan,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = warga.isAktif ? AppColors.success : AppColors.danger;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            child: Text(
              warga.nama.isNotEmpty ? warga.nama[0].toUpperCase() : '?',
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  warga.nama,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${warga.kodeWarga} • Rumah ${warga.nomorRumah ?? '-'}',
                  style: const TextStyle(color: AppColors.body, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  warga.status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onQrCode,
            icon: const Icon(Icons.qr_code_2_outlined),
          ),
          if (canManage)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  onEdit?.call();
                }

                if (value == 'nonaktif') {
                  onNonaktifkan?.call();
                }
              },
              itemBuilder: (context) {
                return [
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  if (warga.isAktif)
                    const PopupMenuItem(
                      value: 'nonaktif',
                      child: Text('Nonaktifkan'),
                    ),
                ];
              },
            ),
        ],
      ),
    );
  }
}
