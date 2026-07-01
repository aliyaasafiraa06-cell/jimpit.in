import '../../../core/services/supabase_service.dart';
import '../models/jimpitan_history_model.dart';

class RiwayatJimpitanService {
  Future<List<JimpitanHistoryModel>> getHistory({
    required int bulan,
    required int tahun,
  }) async {
    final supabase = SupabaseService.client;
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login');
    }

    final profile = await supabase
        .from('profiles')
        .select('role,warga_id')
        .eq('id', user.id)
        .single();

    final role = profile['role']?.toString() ?? '';
    final wargaId = profile['warga_id']?.toString();

    final startDate = DateTime(tahun, bulan, 1);
    final endDate = bulan == 12
        ? DateTime(tahun + 1, 1, 1)
        : DateTime(tahun, bulan + 1, 1);

    var query = supabase
        .from('jimpitan_records')
        .select('''
          id,
          tanggal,
          nominal,
          metode_input,
          created_at,
          warga:warga_id(kode_warga,nama,nomor_rumah,rt,rw),
          petugas:petugas_id(full_name,username),
          session:session_id(status)
        ''')
        .gte('tanggal', _formatDate(startDate))
        .lt('tanggal', _formatDate(endDate));

    if (role == 'warga') {
      if (wargaId == null || wargaId.isEmpty) {
        return [];
      }

      query = query.eq('warga_id', wargaId);
    }

    final rows = await query
        .order('tanggal', ascending: false)
        .order('created_at', ascending: false);

    return rows.map<JimpitanHistoryModel>((row) {
      final data = Map<String, dynamic>.from(row as Map);
      final warga = _asMap(data['warga']);
      final petugas = _asMap(data['petugas']);
      final session = _asMap(data['session']);

      return JimpitanHistoryModel(
        id: data['id'].toString(),
        tanggal: DateTime.parse(data['tanggal'].toString()),
        nominal: double.tryParse(data['nominal'].toString()) ?? 0,
        metodeInput: data['metode_input']?.toString() ?? 'manual',
        createdAt: data['created_at'] == null
            ? null
            : DateTime.tryParse(data['created_at'].toString()),
        kodeWarga: warga?['kode_warga']?.toString(),
        namaWarga: warga?['nama']?.toString(),
        nomorRumah: warga?['nomor_rumah']?.toString(),
        rt: warga?['rt']?.toString(),
        rw: warga?['rw']?.toString(),
        petugasNama: petugas?['full_name']?.toString(),
        petugasUsername: petugas?['username']?.toString(),
        statusSesi: session?['status']?.toString(),
      );
    }).toList();
  }

  Map<String, dynamic>? _asMap(Object? value) {
    if (value == null) {
      return null;
    }

    return Map<String, dynamic>.from(value as Map);
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
  }
}
