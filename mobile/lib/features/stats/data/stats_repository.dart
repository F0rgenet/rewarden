import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/supabase_client.dart';
import '../domain/stats.dart';

part 'stats_repository.g.dart';

@riverpod
StatsRepository statsRepository(Ref ref) {
  return StatsRepository(ref.watch(supabaseClientProvider));
}

class StatsRepository {
  const StatsRepository(this._client);

  final SupabaseClient _client;

  Future<StreakInfo> fetchStreak() async {
    final data = await _client.rpc('get_user_streak') as Map<String, dynamic>;
    return StreakInfo(
      currentStreak: (data['current_streak'] as num).toInt(),
      longestStreak: (data['longest_streak'] as num).toInt(),
    );
  }

  Future<StatsData> fetchStatistics({required int days}) async {
    final data = await _client.rpc(
      'get_user_statistics',
      params: {'p_days': days},
    ) as Map<String, dynamic>;

    return StatsData(
      totalCompleted: (data['total_completed'] as num).toInt(),
      earnedCoins: (data['earned_coins'] as num).toInt(),
      spentCoins: (data['spent_coins'] as num).toInt(),
      dailyChart: (data['daily_chart'] as List)
          .map((item) => DayCount.fromJson(item as Map<String, dynamic>))
          .toList(),
      byCategory: (data['by_category'] as List)
          .map((item) => CategoryShare.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
