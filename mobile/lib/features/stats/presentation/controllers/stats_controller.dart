import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/stats_repository.dart';
import '../../domain/stats.dart';

part 'stats_controller.g.dart';

@riverpod
class StatsPeriodDays extends _$StatsPeriodDays {
  @override
  int build() => 7;

  void set(int days) => state = days;
}

@riverpod
Future<StreakInfo> streak(Ref ref) {
  return ref.watch(statsRepositoryProvider).fetchStreak();
}

@riverpod
Future<StatsData> stats(Ref ref, {required int days}) {
  return ref.watch(statsRepositoryProvider).fetchStatistics(days: days);
}
