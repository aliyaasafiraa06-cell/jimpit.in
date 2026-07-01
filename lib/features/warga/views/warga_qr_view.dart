import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_card.dart';
import '../models/warga_model.dart';
import '../services/qr_service.dart';

class WargaQrView extends StatelessWidget {
  final WargaModel warga;

  const WargaQrView({super.key, required this.warga});

  @override
  Widget build(BuildContext context) {
    final qrData = QrService.generateWargaQrData(warga.kodeWarga);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const BrandedAppBarTitle(title: 'QR Saya')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            warga.nama,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 28,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            warga.kodeWarga,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.body, fontSize: 16),
          ),
          const SizedBox(height: 24),
          AppCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.hairline),
                  ),
                  child: QrImageView(
                    data: qrData,
                    version: QrVersions.auto,
                    size: 240,
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.ink,
                    errorCorrectionLevel: QrErrorCorrectLevel.M,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Data QR Code',
                  style: TextStyle(color: AppColors.body, fontSize: 13),
                ),
                const SizedBox(height: 6),
                SelectableText(
                  qrData,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Informasi Warga',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 14),
                _InfoRow(label: 'Nama', value: warga.nama),
                _InfoRow(label: 'Kode Warga', value: warga.kodeWarga),
                _InfoRow(label: 'Nomor Rumah', value: warga.nomorRumah ?? '-'),
                _InfoRow(
                  label: 'RT/RW',
                  value: '${warga.rt ?? '-'} / ${warga.rw ?? '-'}',
                ),
                _InfoRow(label: 'Status', value: warga.status),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'QR Code ini digunakan pengurus untuk mencatat jimpitan melalui menu scan QR.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.body, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.body, fontSize: 14),
            ),
          ),
          const Text(
            ': ',
            style: TextStyle(color: AppColors.body, fontSize: 14),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
