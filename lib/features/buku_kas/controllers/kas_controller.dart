import 'package:flutter/material.dart';

import '../models/kas_summary_model.dart';
import '../models/kas_transaction_model.dart';
import '../services/kas_service.dart';

class KasController extends ChangeNotifier {
  final KasService _service = KasService();

  bool isLoading = false;
  bool isSubmitting = false;
  String? errorMessage;
  String? formErrorMessage;

  List<KasTransactionModel> transactions = [];
  KasSummaryModel summary = KasSummaryModel.empty();

  int selectedBulan = DateTime.now().month;
  int selectedTahun = DateTime.now().year;

  Future<void> loadTransactions() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      transactions = await _service.getTransactionsByMonth(
        bulan: selectedBulan,
        tahun: selectedTahun,
      );

      _calculateSummary();
    } catch (_) {
      errorMessage = 'Gagal memuat data Buku Kas.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await loadTransactions();
  }

  Future<void> changeFilter({required int bulan, required int tahun}) async {
    selectedBulan = bulan;
    selectedTahun = tahun;
    await loadTransactions();
  }

  Future<bool> addTransaction({
    required DateTime tanggal,
    required String tipe,
    required String kategori,
    required String nominalText,
    required String deskripsi,
  }) async {
    formErrorMessage = null;

    final cleanTipe = tipe.trim().toLowerCase();
    final cleanKategori = kategori.trim();
    final cleanDeskripsi = deskripsi.trim();
    final nominal = double.tryParse(
      nominalText.trim().replaceAll('.', '').replaceAll(',', ''),
    );

    if (cleanTipe != 'pemasukan' && cleanTipe != 'pengeluaran') {
      formErrorMessage = 'Jenis transaksi tidak valid.';
      notifyListeners();
      return false;
    }

    if (cleanKategori.isEmpty) {
      formErrorMessage = 'Kategori transaksi wajib diisi.';
      notifyListeners();
      return false;
    }

    if (nominal == null || nominal <= 0) {
      formErrorMessage = 'Nominal harus lebih dari 0.';
      notifyListeners();
      return false;
    }

    isSubmitting = true;
    notifyListeners();

    try {
      if (cleanTipe == 'pengeluaran') {
        final allowSaldoMinus = await _service.getAllowSaldoMinus();
        final currentSaldo = await _service.getCurrentSaldo();

        if (!allowSaldoMinus && nominal > currentSaldo) {
          formErrorMessage =
              'Pengeluaran tidak boleh melebihi saldo kas saat ini.';
          return false;
        }
      }

      await _service.addTransaction(
        tanggal: tanggal,
        tipe: cleanTipe,
        kategori: cleanKategori,
        deskripsi: cleanDeskripsi.isEmpty ? null : cleanDeskripsi,
        nominal: nominal,
      );

      await loadTransactions();

      return true;
    } catch (_) {
      formErrorMessage = 'Gagal menyimpan transaksi kas.';
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  void _calculateSummary() {
    double pemasukan = 0;
    double pengeluaran = 0;

    for (final item in transactions) {
      if (item.isPemasukan) {
        pemasukan += item.nominal;
      }

      if (item.isPengeluaran) {
        pengeluaran += item.nominal;
      }
    }

    summary = KasSummaryModel.fromTotals(
      pemasukan: pemasukan,
      pengeluaran: pengeluaran,
    );
  }
}
