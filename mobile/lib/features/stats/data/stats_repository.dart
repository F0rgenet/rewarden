import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/supabase_client.dart';
import '../../../core/utils/date_formatter.dart';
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

  /// Статистика собирается из таблиц на клиенте: это быстрее и устойчивее,
  /// чем один тяжёлый RPC, а данные всё равно читаются только свои (RLS).
  Future<StatsData> fetchStatistics({required int days}) async {
    final today = DateTime.now();
    final startDate = today.subtract(Duration(days: days - 1));

    final completions = await _client
        .from('task_completions')
        .select('occurrence_date, tasks(category)')
        .gte('occurrence_date', toIsoDate(startDate));

    final transactions = await _client
        .from('transactions')
        .select('type, currency, amount');

    var earnedCoins = 0;
    var spentCoins = 0;
    for (final row in transactions) {
      final isCoins = row['currency'] == 'coins';
      final amount = (row['amount'] as num).toInt();
      if (!isCoins) {
        continue;
      }
      final type = row['type'] as String;
      if (type == 'task_reward' || type == 'task_reward_reversal') {
        earnedCoins += amount;
      } else if (type == 'reward_purchase' || type == 'conversion') {
        spentCoins += -amount;
      }
    }

    // Дневной график: заполняем нулями дни без выполнений
    final perDay = <String, int>{};
    final byCategory = <String, int>{};
    for (final row in completions) {
      final date = row['occurrence_date'] as String;
      perDay[date] = (perDay[date] ?? 0) + 1;
      final category =
          (row['tasks'] as Map<String, dynamic>?)?['category'] as String? ??
          'other';
      byCategory[category] = (byCategory[category] ?? 0) + 1;
    }

    final dailyChart = <DayCount>[
      for (var i = 0; i < days; i++)
        () {
          final day = startDate.add(Duration(days: i));
          final iso = toIsoDate(day);
          return DayCount(date: day, count: perDay[iso] ?? 0);
        }(),
    ];

    final categoryShares = [
      for (final entry in byCategory.entries)
        CategoryShare(category: entry.key, count: entry.value),
    ]..sort((a, b) => b.count.compareTo(a.count));

    return StatsData(
      totalCompleted: completions.length,
      earnedCoins: earnedCoins,
      spentCoins: spentCoins,
      dailyChart: dailyChart,
      byCategory: categoryShares,
    );
  }
}
