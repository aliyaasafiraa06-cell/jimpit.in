import '../../../core/services/supabase_service.dart';
import '../../auth/models/profile_model.dart';
import '../../warga/models/warga_model.dart';

class ProfileService {
  Future<ProfileModel?> getCurrentProfile() async {
    final userId = SupabaseService.client.auth.currentUser?.id;

    if (userId == null) {
      return null;
    }

    final row = await SupabaseService.client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (row == null) {
      return null;
    }

    return ProfileModel.fromJson(row);
  }

  Future<WargaModel?> getLinkedWarga(String? wargaId) async {
    if (wargaId == null || wargaId.isEmpty) {
      return null;
    }

    final row = await SupabaseService.client
        .from('warga')
        .select()
        .eq('id', wargaId)
        .maybeSingle();

    if (row == null) {
      return null;
    }

    return WargaModel.fromJson(row);
  }
}
