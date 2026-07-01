import 'package:flutter/material.dart';

import '../../warga/services/qr_service.dart';
import '../models/jimpitan_result_model.dart';
import '../models/jimpitan_summary_model.dart';
import '../services/jimpitan_service.dart';

class JimpitanController extends ChangeNotifier {
  final JimpitanService _service = JimpitanService();

  bool isLoading = false;
  bool isSummaryLoading = false;
  String? errorMessage;
  String? summaryErrorMessage;
  double defaultNominal = 500;
  JimpitanResultModel? lastResult;
  JimpitanSummaryModel? todaySummary;

  Future<void> loadDefaultNominal() async {
    try {
      defaultNominal = await _service.getDefaultNominal();
      notifyListeners();
    } catch (_) {
      defaultNominal = 500;
      notifyListeners();
    }
  }

  Future<void> loadTodaySummary() async {
    summaryErrorMessage = null;
    isSummaryLoading = true;
    notifyListeners();

    try {
      todaySummary = await _service.getTodaySummary();
    } catch (error) {
      summaryErrorMessage = _cleanErrorMessage(error.toString());
      todaySummary ??= JimpitanSummaryModel.empty();
    } finally {
      isSummaryLoading = false;
      notifyListeners();
    }
  }

  Future<bool> closeTodaySession() async {
    summaryErrorMessage = null;
    isSummaryLoading = true;
    notifyListeners();

    try {
      todaySummary = await _service.closeTodaySession();
      return true;
    } catch (error) {
      summaryErrorMessage = _cleanErrorMessage(error.toString());
      return false;
    } finally {
      isSummaryLoading = false;
      notifyListeners();
    }
  }

  Future<bool> recordManual({
    required String kodeWarga,
    required String nominalText,
  }) async {
    errorMessage = null;
    lastResult = null;

    final cleanKode = kodeWarga.trim().toUpperCase();
    final nominal = _parseNominal(nominalText);

    if (cleanKode.isEmpty) {
      errorMessage = 'Kode warga wajib diisi.';
      notifyListeners();
      return false;
    }

    if (nominal == null || nominal <= 0) {
      errorMessage = 'Nominal jimpitan harus lebih dari 0.';
      notifyListeners();
      return false;
    }

    isLoading = true;
    notifyListeners();

    try {
      lastResult = await _service.recordManual(
        kodeWarga: cleanKode,
        nominal: nominal,
      );

      await loadTodaySummary();

      return true;
    } catch (error) {
      errorMessage = _cleanErrorMessage(error.toString());
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> recordQr({
    required String qrData,
    required String nominalText,
  }) async {
    errorMessage = null;
    lastResult = null;

    final nominal = _parseNominal(nominalText);

    if (!QrService.isValidJimpitanQr(qrData)) {
      errorMessage = 'Format QR Code tidak valid.';
      notifyListeners();
      return false;
    }

    if (nominal == null || nominal <= 0) {
      errorMessage = 'Nominal jimpitan harus lebih dari 0.';
      notifyListeners();
      return false;
    }

    final kodeWarga = QrService.extractKodeWarga(qrData);

    isLoading = true;
    notifyListeners();

    try {
      lastResult = await _service.recordQr(
        kodeWarga: kodeWarga,
        nominal: nominal,
      );

      await loadTodaySummary();

      return true;
    } catch (error) {
      errorMessage = _cleanErrorMessage(error.toString());
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  double? _parseNominal(String value) {
    return double.tryParse(
      value.trim().replaceAll('.', '').replaceAll(',', ''),
    );
  }

  String _cleanErrorMessage(String rawError) {
    if (rawError.contains('Warga sudah dicatat')) {
      return 'Warga sudah dicatat hari ini.';
    }

    if (rawError.contains('Warga tidak ditemukan')) {
      return 'Warga tidak ditemukan atau status warga nonaktif.';
    }

    if (rawError.contains('Sesi jimpitan hari ini sudah ditutup')) {
      return 'Sesi jimpitan hari ini sudah ditutup.';
    }

    if (rawError.contains('Belum ada jimpitan')) {
      return 'Belum ada data jimpitan yang dapat ditutup hari ini.';
    }

    if (rawError.contains('Akses ditolak')) {
      return 'Hanya admin atau pengurus yang dapat mengelola jimpitan.';
    }

    return 'Proses jimpitan gagal. Periksa data lalu coba lagi.';
  }
}