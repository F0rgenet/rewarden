import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/coin_formatter.dart';
import '../../../shared/widgets/app_error.dart';
import '../domain/stats.dart';
import 'controllers/stats_controller.dart';
import 'widgets/category_donut.dart';
import 'widgets/period_toggle.dart';
import 'widgets/stat_card.dart';
import 'widgets/weekly_bars_chart.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(streakProvider);
    final periodDays = ref.watch(statsPeriodDaysProvider);
    final stats = ref.watch(statsProvider(days: periodDays));

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Статистика', style: AppTypography.screenTitle),
              const SizedBox(height: AppSpacing.xl),
              PeriodToggle(
                selected: periodDays == 7
                    ? StatsPeriod.week
                    : StatsPeriod.month,
                onSelect: (selected) => ref
                    .read(statsPeriodDaysProvider.notifier)
                    .set(selected == StatsPeriod.week ? 7 : 30),
              ),
              const SizedBox(height: AppSpacing.lg),
              stats.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.xxl),
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                ),
                error: (error, stackTrace) =>
                    AppError(error, showDetails: true),
                data: (data) =>
                    data.totalCompleted == 0 &&
                        data.earnedCoins == 0 &&
                        data.spentCoins == 0
                    ? Column(
                        children: [
                          const SizedBox(height: AppSpacing.xxl),
                          const Center(
                            child: Text(
                              'Статистика появится после\nпервой выполненной задачи',
                              style: AppTypography.stubCaption,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxl),
                          _ChartCard(
                            title: 'Категории задач',
                            child: CategoryDonut(segments: _donut(data)),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: StatCard(
                                  icon: Icons.check_circle_rounded,
                                  iconColor: AppColors.success,
                                  value: '${data.totalCompleted}',
                                  caption: 'выполнено',
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: StatCard(
                                  icon: Icons.monetization_on_rounded,
                                  iconColor: AppColors.gold,
                                  value: formatCoins(data.earnedCoins),
                                  caption: 'заработано',
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: StatCard(
                                  icon: Icons.shopping_bag_rounded,
                                  iconColor: AppColors.secondary,
                                  value: formatCoins(data.spentCoins),
                                  caption: 'потрачено',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: StatCard(
                                  icon: Icons.local_fire_department_rounded,
                                  iconColor: AppColors.primary,
                                  value:
                                      '${streak.asData?.value.currentStreak ?? 0}',
                                  caption: 'серия дней',
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: StatCard(
                                  icon: Icons.emoji_events_rounded,
                                  iconColor: AppColors.gold,
                                  value:
                                      '${streak.asData?.value.longestStreak ?? 0}',
                                  caption: 'рекорд',
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              const Expanded(child: SizedBox()),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          _ChartCard(
                            title: 'Выполненные задачи',
                            child: Column(
                              children: [
                                WeeklyBarsChart(bars: _bars(data, periodDays)),
                                const SizedBox(height: AppSpacing.sm),
                                BarLabels(labels: _barLabels(data, periodDays)),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          _ChartCard(
                            title: 'Категории задач',
                            child: CategoryDonut(segments: _donut(data)),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }

  static List<BarData> _bars(StatsData data, int days) {
    final chart = data.dailyChart;
    if (days == 7) {
      return [
        for (final day in chart)
          BarData(
            _weekdayLabel(day.date),
            day.count,
            isHighlighted: day.date.weekday >= 6,
          ),
      ];
    }
    final chunk = (chart.length / 4).ceil();
    final bars = <BarData>[];
    for (var i = 0; i < 4; i++) {
      final slice = chart.skip(i * chunk).take(chunk).toList();
      final sum = slice.fold(0, (acc, day) => acc + day.count);
      bars.add(BarData('Нед ${i + 1}', sum));
    }
    return bars;
  }

  static List<String> _barLabels(StatsData data, int days) {
    return _bars(data, days).map((bar) => bar.label).toList();
  }

  static String _weekdayLabel(DateTime date) {
    const labels = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
    return labels[date.weekday - 1];
  }

  static List<DonutSegment> _donut(StatsData data) {
    final total = data.byCategory.fold(0, (acc, item) => acc + item.count);
    if (total == 0) {
      return [];
    }
    const palette = [
      AppColors.secondary,
      AppColors.primary,
      AppColors.success,
      AppColors.textSecondary,
    ];
    return [
      for (final (index, item) in data.byCategory.indexed)
        DonutSegment(
          label: _categoryLabel(item.category),
          fraction: item.count / total,
          color: palette[index % palette.length],
        ),
    ];
  }

  static String _categoryLabel(String category) => switch (category) {
    'study' => 'Учёба',
    'work' => 'Работа',
    'sport' => 'Спорт',
    _ => 'Другое',
  };
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.subsectionTitle),
          const SizedBox(height: AppSpacing.lg),
          child,
        ],
      ),
    );
  }
}
