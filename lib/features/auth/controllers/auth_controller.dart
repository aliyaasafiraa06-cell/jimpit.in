import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/helpers/role_access_helper.dart';
import '../models/profile_model.dart';
import '../services/auth_service.dart';

class AuthController extends ChangeNotifier {
  final AuthService _authService = AuthService();

  String selectedRole = AppConstants.rolePengurus;
  bool isLoading = false;
  bool isCheckingSession = false;
  String? errorMessage;
  ProfileModel? currentProfile;

  void changeRole(String role) {
    selectedRole = role;
    errorMessage = null;
    notifyListeners();
  }

  Future<bool> checkSession() async {
    isCheckingSession = true;
    errorMessage = null;
    notifyListeners();

    try {
      if (!_authService.hasActiveSession()) {
        currentProfile = null;
        return false;
      }

      final profile = await _authService.getCurrentProfile();

      if (profile == null) {
        currentProfile = null;
        return false;
      }

      if (!profile.isActive) {
        currentProfile = null;
        errorMessage = 'Akun tidak aktif.';
        return false;
      }

      currentProfile = profile;
      return true;
    } catch (_) {
      currentProfile = null;
      return false;
    } finally {
      isCheckingSession = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    errorMessage = null;

    if (username.trim().isEmpty) {
      errorMessage = 'Username wajib diisi.';
      notifyListeners();
      return false;
    }

    if (password.trim().isEmpty) {
      errorMessage = 'Kata sandi wajib diisi.';
      notifyListeners();
      return false;
    }

    isLoading = true;
    notifyListeners();

    try {
      final profile = await _authService.login(
        username: username,
        password: password,
      );

      if (!profile.isActive) {
        errorMessage = 'Akun tidak aktif.';
        await _authService.logout();
        return false;
      }

      final isAdminOrPengurus = RoleAccessHelper.isAdminOrPengurus(
        profile.role,
      );

      if (selectedRole == AppConstants.rolePengurus && !isAdminOrPengurus) {
        errorMessage = 'Akun ini bukan akun pengurus.';
        await _authService.logout();
        return false;
      }

      if (selectedRole == AppConstants.roleWarga &&
          profile.role != AppConstants.roleWarga) {
        errorMessage = 'Akun ini bukan akun warga.';
        await _authService.logout();
        return false;
      }

      currentProfile = profile;
      return true;
    } catch (_) {
      errorMessage = 'Login gagal. Periksa username dan kata sandi.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    isLoading = true;
    notifyListeners();

    await _authService.logout();

    currentProfile = null;
    isLoading = false;
    notifyListeners();
  }
}
