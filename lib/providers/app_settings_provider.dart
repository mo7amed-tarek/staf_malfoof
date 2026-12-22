import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_settings_model.dart';
import 'auth_provider.dart';

final appSettingsProvider =
    NotifierProvider<AppSettingsController, AppSettingsModel>(
  AppSettingsController.new,
);

class AppSettingsController extends Notifier<AppSettingsModel> {
  RealtimeChannel? _channel;

  SupabaseClient get _client => ref.read(supabaseClientProvider);

  @override
  AppSettingsModel build() {
    ref.onDispose(() {
      _unsubscribe();
    });

    Future.microtask(() async {
      await fetchSettings();
      _subscribeRealtime();
    });

    return AppSettingsModel.defaults();
  }

  Future<void> fetchSettings() async {
    try {
      final settings = await _client
          .from('app_settings')
          .select()
          .eq('id', 1)
          .maybeSingle();

      if (settings != null) {
        state = AppSettingsModel.fromJson(settings);
      }
    } catch (_) {
      // Keep current/default settings if fetch fails transiently.
    }
  }

  void _subscribeRealtime() {
    _unsubscribe();
    final channel = _client.channel('public:app_settings:id=1');
    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'app_settings',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: 1,
          ),
          callback: (payload) {
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              state = AppSettingsModel.fromJson(record);
            }
          },
        )
        .subscribe();
    _channel = channel;
  }

  void _unsubscribe() {
    final channel = _channel;
    if (channel != null) {
      _client.removeChannel(channel);
      _channel = null;
    }
  }
}
