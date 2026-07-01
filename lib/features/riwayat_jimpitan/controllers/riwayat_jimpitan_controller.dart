import 'package:flutter/material.dart';

import '../models/jimpitan_history_model.dart';
import '../services/riwayat_jimpitan_service.dart';

class RiwayatJimpitanController extends ChangeNotifier {
  final RiwayatJimpitanService _service = RiwayatJimpitanService();

  bool isLoading = false;
  String? errorMessage;

  List<JimpitanHistoryModel> histories = [];

  int selectedBulan = DateTime.now().month;
  int selectedTahun = DateTime.now().year;

  double totalNominal = 0;
  int totalQr = 0;
  int totalManual = 0;

  int get totalCatatan => histories.length;

  Future<void> loadHistory() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      histories = await _service.getHistory(
        bulan: selectedBulan,
        tahun: selectedTahun,
      );

      _calculateSummary();
    } catch (error) {
      errorMessage = _cleanErrorMessage(error.toString());
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await loadHistory();
  }

  Future<void> changeFilter({required int bulan, required int tahun}) async {
    selectedBulan = bulan;
    selectedTahun = tahun;

    await loadHistory();
  }

  void _calculateSummary() {
    double nominal = 0;
    int qr = 0;
    int manual = 0;

    for (final item in histories) {
      nominal += item.nominal;

      if (item.isQr) {
        qr++;
      }

      if (item.isManual) {
        manual++;
      }
    }

    totalNominal = nominal;
    totalQr = qr;
    totalManual = manual;
  }

  String _cleanErrorMessage(String rawError) {
    if (rawError.contains('Pengguna belum login')) {
      return 'Pengguna belum login.';
    }

    if (rawError.contains('Akun warga belum terhubung')) {
      return 'Akun warga belum terhubung dengan data warga.';
    }

    if (rawError.contains('Akses ditolak')) {
      return 'Akses ditolak. Anda tidak memiliki izin.';
    }

    if (rawError.contains('Bulan tidak valid')) {
      return 'Bulan yang dipilih tidak valid.';
    }

    if (rawError.contains('Tahun tidak valid')) {
      return 'Tahun yang dipilih tidak valid.';
    }

    return 'Gagal memuat riwayat jimpitan.';
  }
}
