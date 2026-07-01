import '../../../core/services/supabase_service.dart';
import '../models/warga_model.dart';

class WargaService {
  Future<List<WargaModel>> getAllWarga() async {
    final rows = await SupabaseService.client
        .from('warga')
        .select()
        .order('kode_warga', ascending: true);

    return rows.map<WargaModel>((row) {
      return WargaModel.fromJson(row);
    }).toList();
  }

  Future<WargaModel?> getCurrentUserWarga() async {
    final userId = SupabaseService.client.auth.currentUser?.id;

    if (userId == null) {
      throw Exception('Pengguna belum login.');
    }

    final profile = await SupabaseService.client
        .from('profiles')
        .select('warga_id')
        .eq('id', userId)
        .maybeSingle();

    final wargaId = profile?['warga_id']?.toString();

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

  Future<String> getNextKodeWarga() async {
    final rows = await SupabaseService.client
        .from('warga')
        .select('kode_warga')
        .like('kode_warga', 'W%');

    int maxNumber = 0;

    for (final row in rows) {
      final code = row['kode_warga']?.toString().toUpperCase() ?? '';
      final match = RegExp(r'^W(\d+)$').firstMatch(code);
      final number = int.tryParse(match?.group(1) ?? '') ?? 0;

      if (number > maxNumber) {
        maxNumber = number;
      }
    }

    final nextNumber = maxNumber + 1;
    return 'W${nextNumber.toString().padLeft(3, '0')}';
  }

  Future<void> addWarga({
    required String kodeWarga,
    required String nama,
    String? nomorRumah,
    String? rt,
    String? rw,
    String? alamat,
  }) async {
    await SupabaseService.client.from('warga').insert({
      'kode_warga': kodeWarga.trim().toUpperCase(),
      'nama': nama.trim(),
      'nomor_rumah': _emptyToNull(nomorRumah),
      'rt': _emptyToNull(rt),
      'rw': _emptyToNull(rw),
      'alamat': _emptyToNull(alamat),
      'status': 'aktif',
    });
  }

  Future<void> updateWarga({
    required String id,
    required String kodeWarga,
    required String nama,
    String? nomorRumah,
    String? rt,
    String? rw,
    String? alamat,
    required String status,
  }) async {
    await SupabaseService.client
        .from('warga')
        .update({
          'kode_warga': kodeWarga.trim().toUpperCase(),
          'nama': nama.trim(),
          'nomor_rumah': _emptyToNull(nomorRumah),
          'rt': _emptyToNull(rt),
          'rw': _emptyToNull(rw),
          'alamat': _emptyToNull(alamat),
          'status': status,
        })
        .eq('id', id);
  }

  Future<void> nonaktifkanWarga(String id) async {
    await SupabaseService.client
        .from('warga')
        .update({'status': 'nonaktif'})
        .eq('id', id);
  }

  String? _emptyToNull(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }

    return trimmed;
  }
}
