import 'package:flutter/material.dart';

import '../../auth/models/profile_model.dart';
import '../../warga/models/warga_model.dart';
import '../services/profile_service.dart';

class ProfileController extends ChangeNotifier {
  final ProfileService _service = ProfileService();

  bool isLoading = false;
  String? errorMessage;
  ProfileModel? profile;
  WargaModel? linkedWarga;

  Future<void> loadProfile() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      profile = await _service.getCurrentProfile();
      linkedWarga = await _service.getLinkedWarga(profile?.wargaId);

      if (profile == null) {
        errorMessage = 'Profil pengguna tidak ditemukan.';
      }
    } catch (_) {
      errorMessage = 'Gagal memuat profil.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
