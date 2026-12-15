import 'package:freezed_annotation/freezed_annotation.dart';

part 'stats.freezed.dart';

@freezed
abstract class StreakInfo with _$StreakInfo {
  const StreakInfo._();

  const factory StreakInfo({
    required int currentStreak,
    required int longestStreak,
  }) = _StreakInfo;

  factory StreakInfo.fromJson(Map<String, dynamic> json) {
    return StreakInfo(
      currentStreak: (json['current_streak'] as num).toInt(),
      longestStreak: (json['longest_streak'] as num).toInt(),
    );
  }
}

@freezed
abstract class DayCount with _$DayCount {
  const DayCount._();

  const factory DayCount({required DateTime date, required int count}) =
      _DayCount;

  factory DayCount.fromJson(Map<String, dynamic> json) {
    return DayCount(
      date: DateTime.parse(json['date'] as String),
      count: (json['count'] as num).toInt(),
    );
  }
}

@freezed
abstract class CategoryShare with _$CategoryShare {
  const CategoryShare._();

  const factory CategoryShare({required String category, required int count}) =
      _CategoryShare;

  factory CategoryShare.fromJson(Map<String, dynamic> json) {
    return CategoryShare(
      category: json['category'] as String,
      count: (json['count'] as num).toInt(),
    );
  }
}

@freezed
abstract class StatsData with _$StatsData {
  const StatsData._();

  const factory StatsData({
    required int totalCompleted,
    required int earnedCoins,
    required int spentCoins,
    required List<DayCount> dailyChart,
    required List<CategoryShare> byCategory,
  }) = _StatsData;

  factory StatsData.fromJson(Map<String, dynamic> json) {
    return StatsData(
      totalCompleted: (json['total_completed'] as num).toInt(),
      earnedCoins: (json['earned_coins'] as num).toInt(),
      spentCoins: (json['spent_coins'] as num).toInt(),
      dailyChart:
          (json['daily_chart'] as List<dynamic>?)
              ?.map((item) => DayCount.fromJson(item as Map<String, dynamic>))
              .toList() ??
          const [],
      byCategory:
          (json['by_category'] as List<dynamic>?)
              ?.map(
                (item) => CategoryShare.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    );
  }
}
