import '../../../core/services/supabase_service.dart';
import '../models/jimpitan_result_model.dart';
import '../models/jimpitan_summary_model.dart';

class JimpitanService {
  Future<double> getDefaultNominal() async {
    final row = await SupabaseService.client
        .from('app_settings')
        .select('value')
        .eq('key', 'default_jimpitan_nominal')
        .maybeSingle();

    if (row == null) {
      return 500;
    }

    return double.tryParse(row['value'].toString()) ?? 500;
  }

  Future<JimpitanResultModel> recordManual({
    required String kodeWarga,
    required double nominal,
  }) async {
    final response = await SupabaseService.client.rpc(
      'record_jimpitan_by_kode',
      params: {
        'p_kode_warga': kodeWarga,
        'p_nominal': nominal,
        'p_metode_input': 'manual',
      },
    );

    final json = Map<String, dynamic>.from(response as Map);

    return JimpitanResultModel.fromJson(json);
  }

  Future<JimpitanResultModel> recordQr({
    required String kodeWarga,
    required double nominal,
  }) async {
    final response = await SupabaseService.client.rpc(
      'record_jimpitan_by_kode',
      params: {
        'p_kode_warga': kodeWarga,
        'p_nominal': nominal,
        'p_metode_input': 'qr',
      },
    );

    final json = Map<String, dynamic>.from(response as Map);

    return JimpitanResultModel.fromJson(json);
  }

  Future<JimpitanSummaryModel> getTodaySummary() async {
    final response = await SupabaseService.client.rpc(
      'get_today_jimpitan_summary',
    );

    final json = Map<String, dynamic>.from(response as Map);

    return JimpitanSummaryModel.fromJson(json);
  }

  Future<JimpitanSummaryModel> closeTodaySession() async {
    final response = await SupabaseService.client.rpc(
      'close_today_jimpitan_session',
    );

    final json = Map<String, dynamic>.from(response as Map);

    return JimpitanSummaryModel.fromJson(json);
  }
}