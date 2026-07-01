import 'package:flutter/material.dart';

import '../models/warga_model.dart';
import '../services/warga_service.dart';

class WargaController extends ChangeNotifier {
  final WargaService _wargaService = WargaService();

  bool isLoading = false;
  String? errorMessage;
  String searchQuery = '';

  List<WargaModel> wargaList = [];
  WargaModel? currentWarga;

  List<WargaModel> get filteredWargaList {
    final query = searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return wargaList;
    }

    return wargaList.where((warga) {
      final kode = warga.kodeWarga.toLowerCase();
      final nama = warga.nama.toLowerCase();
      final rumah = warga.nomorRumah?.toLowerCase() ?? '';

      return kode.contains(query) ||
          nama.contains(query) ||
          rumah.contains(query);
    }).toList();
  }

  Future<void> loadWarga() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      wargaList = await _wargaService.getAllWarga();
    } catch (_) {
      errorMessage = 'Gagal memuat data warga.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCurrentUserWarga() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      currentWarga = await _wargaService.getCurrentUserWarga();
      wargaList = currentWarga == null ? [] : [currentWarga!];

      if (currentWarga == null) {
        errorMessage = 'Akun warga belum terhubung dengan data warga.';
      }
    } catch (_) {
      errorMessage = 'Gagal memuat data warga pribadi.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<String> getNextKodeWarga() async {
    try {
      return await _wargaService.getNextKodeWarga();
    } catch (_) {
      return '';
    }
  }

  void search(String value) {
    searchQuery = value;
    notifyListeners();
  }

  Future<bool> addWarga({
    required String kodeWarga,
    required String nama,
    String? nomorRumah,
    String? rt,
    String? rw,
    String? alamat,
  }) async {
    if (!_validate(kodeWarga: kodeWarga, nama: nama)) {
      return false;
    }

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _wargaService.addWarga(
        kodeWarga: kodeWarga,
        nama: nama,
        nomorRumah: nomorRumah,
        rt: rt,
        rw: rw,
        alamat: alamat,
      );

      await loadWarga();
      return true;
    } catch (_) {
      errorMessage = 'Gagal menambah warga. Kode warga mungkin sudah dipakai.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateWarga({
    required String id,
    required String kodeWarga,
    required String nama,
    String? nomorRumah,
    String? rt,
    String? rw,
    String? alamat,
    required String status,
  }) async {
    if (!_validate(kodeWarga: kodeWarga, nama: nama)) {
      return false;
    }

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _wargaService.updateWarga(
        id: id,
        kodeWarga: kodeWarga,
        nama: nama,
        nomorRumah: nomorRumah,
        rt: rt,
        rw: rw,
        alamat: alamat,
        status: status,
      );

      await loadWarga();
      return true;
    } catch (_) {
      errorMessage = 'Gagal mengubah data warga.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> nonaktifkanWarga(String id) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _wargaService.nonaktifkanWarga(id);
      await loadWarga();
    } catch (_) {
      errorMessage = 'Gagal menonaktifkan warga.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  bool _validate({required String kodeWarga, required String nama}) {
    final cleanKode = kodeWarga.trim().toUpperCase();

    if (cleanKode.isEmpty) {
      errorMessage = 'Kode warga wajib diisi.';
      notifyListeners();
      return false;
    }

    if (!RegExp(r'^W\d{3,}$').hasMatch(cleanKode)) {
      errorMessage = 'Format kode warga harus seperti W001.';
      notifyListeners();
      return false;
    }

    if (nama.trim().isEmpty) {
      errorMessage = 'Nama warga wajib diisi.';
      notifyListeners();
      return false;
    }

    return true;
  }
}
