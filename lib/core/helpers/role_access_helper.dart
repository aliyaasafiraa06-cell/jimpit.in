import '../constants/app_constants.dart';

class RoleAccessHelper {
  RoleAccessHelper._();

  static bool isAdmin(String role) {
    return role == AppConstants.roleAdmin;
  }

  static bool isPengurus(String role) {
    return role == AppConstants.rolePengurus;
  }

  static bool isWarga(String role) {
    return role == AppConstants.roleWarga;
  }

  static bool isAdminOrPengurus(String role) {
    return isAdmin(role) || isPengurus(role);
  }

  static bool canViewDashboard(String role) {
    return isAdminOrPengurus(role) || isWarga(role);
  }

  static bool canManageJimpitan(String role) {
    return isAdminOrPengurus(role);
  }

  static bool canScanQr(String role) {
    return isAdminOrPengurus(role);
  }

  static bool canCloseJimpitanSession(String role) {
    return isAdminOrPengurus(role);
  }

  static bool canViewBukuKas(String role) {
    return isAdminOrPengurus(role) || isWarga(role);
  }

  static bool canAddKasTransaction(String role) {
    return isAdminOrPengurus(role);
  }

  static bool canViewRiwayatJimpitan(String role) {
    return isAdminOrPengurus(role) || isWarga(role);
  }

  static bool canViewDataWarga(String role) {
    return isAdminOrPengurus(role);
  }

  static bool canManageDataWarga(String role) {
    return isAdminOrPengurus(role);
  }

  static String dashboardTitle(String role) {
    if (isWarga(role)) {
      return 'Dashboard Warga';
    }

    if (isAdmin(role)) {
      return 'Dashboard Admin';
    }

    return 'Dashboard Pengurus';
  }

  static String roleLabel(String role) {
    if (isAdmin(role)) {
      return 'Admin';
    }

    if (isPengurus(role)) {
      return 'Pengurus';
    }

    if (isWarga(role)) {
      return 'Warga';
    }

    return 'Pengguna';
  }
}
