import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/supabase_client.dart';
import '../domain/profile.dart';

part 'profile_repository.g.dart';

@riverpod
ProfileRepository profileRepository(Ref ref) {
  return ProfileRepository(ref.watch(supabaseClientProvider));
}

class ProfileRepository {
  const ProfileRepository(this._client);

  final SupabaseClient _client;

  Future<Profile> fetch() async {
    final row = await _client.from('profiles').select().single();
    return Profile.fromJson(row);
  }

  Future<void> update({
    String? displayName,
    String? timezone,
    bool? notificationsEnabled,
  }) async {
    await _client
        .from('profiles')
        .update({
          'display_name': ?displayName,
          'timezone': ?timezone,
          'notifications_enabled': ?notificationsEnabled,
        })
        .eq('id', _client.auth.currentUser!.id);
  }

  /// Курс конвертации хранится только на сервере (app_config);
  /// клиент читает его исключительно для отображения.
  Future<int> fetchCoinsPerRuble() async {
    final row = await _client
        .from('app_config')
        .select('value')
        .eq('key', 'coins_per_ruble')
        .single();
    return (row['value'] as num).toInt();
  }
}
