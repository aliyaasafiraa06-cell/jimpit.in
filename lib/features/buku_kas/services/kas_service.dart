import '../../../core/services/supabase_service.dart';
import '../models/kas_transaction_model.dart';

class KasService {
  Future<List<KasTransactionModel>> getTransactionsByMonth({
    required int bulan,
    required int tahun,
  }) async {
    final startDate = DateTime(tahun, bulan, 1);
    final endDate = bulan == 12
        ? DateTime(tahun + 1, 1, 1)
        : DateTime(tahun, bulan + 1, 1);

    final response = await SupabaseService.client
        .from('kas_transactions')
        .select()
        .gte('tanggal', _formatDate(startDate))
        .lt('tanggal', _formatDate(endDate))
        .order('tanggal', ascending: false)
        .order('created_at', ascending: false);

    final rows = response as List<dynamic>;

    return rows
        .map(
          (row) => KasTransactionModel.fromJson(
            Map<String, dynamic>.from(row as Map),
          ),
        )
        .toList();
  }


  Future<double> getCurrentSaldo() async {
    final rows = await SupabaseService.client
        .from('kas_transactions')
        .select('tipe, nominal');

    double pemasukan = 0;
    double pengeluaran = 0;

    for (final row in rows) {
      final data = Map<String, dynamic>.from(row as Map);
      final tipe = data['tipe']?.toString().toLowerCase() ?? '';
      final nominal = double.tryParse(data['nominal'].toString()) ?? 0;

      if (tipe == 'pemasukan') {
        pemasukan += nominal;
      }

      if (tipe == 'pengeluaran') {
        pengeluaran += nominal;
      }
    }

    return pemasukan - pengeluaran;
  }

  Future<bool> getAllowSaldoMinus() async {
    final row = await SupabaseService.client
        .from('app_settings')
        .select('value')
        .eq('key', 'allow_saldo_minus')
        .maybeSingle();

    final value = row?['value']?.toString().toLowerCase().trim();
    return value == 'true' || value == '1' || value == 'ya';
  }

  Future<void> addTransaction({
    required DateTime tanggal,
    required String tipe,
    required String kategori,
    required String? deskripsi,
    required double nominal,
  }) async {
    final userId = SupabaseService.client.auth.currentUser?.id;

    if (userId == null) {
      throw Exception('Pengguna belum login.');
    }

    await SupabaseService.client.from('kas_transactions').insert({
      'tanggal': _formatDate(tanggal),
      'tipe': tipe,
      'kategori': kategori,
      'deskripsi': deskripsi,
      'nominal': nominal,
      'sumber': 'manual',
      'reference_id': null,
      'created_by': userId,
    });
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
  }
}
