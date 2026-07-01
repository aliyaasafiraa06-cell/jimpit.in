import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/supabase_service.dart';

class DashboardRealtimeService {
  RealtimeChannel? _channel;

  bool get isSubscribed => _channel != null;

  void subscribe({
    required void Function() onDataChanged,
    required void Function(String message) onError,
  }) {
    if (_channel != null) {
      return;
    }

    _channel = SupabaseService.client
        .channel('dashboard_realtime_channel')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'kas_transactions',
          callback: (_) => onDataChanged(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'jimpitan_records',
          callback: (_) => onDataChanged(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'jimpitan_sessions',
          callback: (_) => onDataChanged(),
        )
        .subscribe();
  }

  Future<void> unsubscribe() async {
    final channel = _channel;

    if (channel == null) {
      return;
    }

    await SupabaseService.client.removeChannel(channel);
    _channel = null;
  }
}
