import '../../../core/constants/app_constants.dart';
import '../../../core/services/supabase_service.dart';
import '../models/profile_model.dart';

class AuthService {
  String usernameToInternalEmail(String username) {
    final cleanUsername = username.trim().toLowerCase();
    return '$cleanUsername@${AppConstants.internalEmailDomain}';
  }

  Future<String> _resolveLoginEmail(String username) async {
    final cleanUsername = username.trim().toLowerCase();

    try {
      final row = await SupabaseService.client
          .from('profiles')
          .select('email')
          .eq('username', cleanUsername)
          .maybeSingle();

      final email = row?['email']?.toString().trim();
      if (email != null && email.isNotEmpty) {
        return email;
      }
    } catch (_) {
      // Schema PRD tidak mewajibkan kolom email di profiles.
      // Jika kolom email belum ada, aplikasi tetap memakai email internal.
    }

    return usernameToInternalEmail(cleanUsername);
  }

  Future<ProfileModel> login({
    required String username,
    required String password,
  }) async {
    final email = await _resolveLoginEmail(username);

    final authResponse = await SupabaseService.client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    final user = authResponse.user;

    if (user == null) {
      throw Exception('User tidak ditemukan.');
    }

    final profileJson = await SupabaseService.client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .single();

    return ProfileModel.fromJson(profileJson);
  }

  Future<ProfileModel?> getCurrentProfile() async {
    final user = SupabaseService.client.auth.currentUser;

    if (user == null) {
      return null;
    }

    final profileJson = await SupabaseService.client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (profileJson == null) {
      return null;
    }

    final profile = ProfileModel.fromJson(profileJson);

    if (!profile.isActive) {
      await logout();
      return null;
    }

    return profile;
  }

  bool hasActiveSession() {
    return SupabaseService.client.auth.currentSession != null;
  }

  Future<void> logout() async {
    await SupabaseService.client.auth.signOut();
  }
}
