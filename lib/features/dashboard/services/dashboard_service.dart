import '../../../core/services/supabase_service.dart';
import '../models/dashboard_summary_model.dart';

class DashboardService {
  Future<DashboardSummaryModel> getDashboardSummary() async {
    final response = await SupabaseService.client
        .from('kas_transactions')
        .select('tanggal, tipe, nominal, sumber');

    final rows = response as List<dynamic>;
    final now = DateTime.now();
    final today = _formatDate(now);

    double totalPemasukan = 0;
    double totalPengeluaran = 0;
    double totalJimpitan = 0;
    double totalJimpitanBulanIni = 0;
    double totalJimpitanHariIni = 0;

    for (final row in rows) {
      final data = Map<String, dynamic>.from(row as Map);
      final tipe = data['tipe']?.toString().toLowerCase() ?? '';
      final sumber = data['sumber']?.toString().toLowerCase() ?? '';
      final tanggalText = data['tanggal']?.toString() ?? '';
      final nominal = double.tryParse(data['nominal'].toString()) ?? 0;

      if (tipe == 'pemasukan') {
        totalPemasukan += nominal;
      }

      if (tipe == 'pengeluaran') {
        totalPengeluaran += nominal;
      }

      if (sumber == 'jimpitan') {
        totalJimpitan += nominal;

        final tanggal = DateTime.tryParse(tanggalText);
        if (tanggal != null &&
            tanggal.year == now.year &&
            tanggal.month == now.month) {
          totalJimpitanBulanIni += nominal;
        }

        if (tanggalText == today) {
          totalJimpitanHariIni += nominal;
        }
      }
    }

    return DashboardSummaryModel(
      totalKas: totalPemasukan - totalPengeluaran,
      totalPemasukan: totalPemasukan,
      totalPengeluaran: totalPengeluaran,
      totalJimpitan: totalJimpitan,
      totalJimpitanBulanIni: totalJimpitanBulanIni,
      totalJimpitanHariIni: totalJimpitanHariIni,
    );
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
  }
}
