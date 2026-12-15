import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import 'widgets/category_donut.dart';
import 'widgets/period_toggle.dart';
import 'widgets/stat_card.dart';
import 'widgets/weekly_bars_chart.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  StatsPeriod _period = StatsPeriod.week;

  static const _weekBars = [
    BarData('Пн', 4),
    BarData('Вт', 6),
    BarData('Ср', 3),
    BarData('Чт', 7),
    BarData('Пт', 5),
    BarData('Сб', 8, isHighlighted: true),
    BarData('Вс', 6, isHighlighted: true),
  ];

  static const _monthBars = [
    BarData('Нед 1', 52),
    BarData('Нед 2', 48),
    BarData('Нед 3', 61),
    BarData('Нед 4', 57),
  ];

  @override
  Widget build(BuildContext context) {
    final bars = _period == StatsPeriod.week ? _weekBars : _monthBars;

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
                selected: _period,
                onSelect: (period) => setState(() => _period = period),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      icon: Icons.check_circle_rounded,
                      iconColor: AppColors.success,
                      value: _period == StatsPeriod.week ? '18' : '74',
                      caption: 'выполнено',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: StatCard(
                      icon: Icons.monetization_on_rounded,
                      iconColor: AppColors.gold,
                      value: '1 250',
                      caption: 'заработано',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: StatCard(
                      icon: Icons.shopping_bag_rounded,
                      iconColor: AppColors.secondary,
                      value: '820',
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
                      value: '7',
                      caption: 'серия дней',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: StatCard(
                      icon: Icons.emoji_events_rounded,
                      iconColor: AppColors.gold,
                      value: '12',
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
                    WeeklyBarsChart(bars: bars),
                    const SizedBox(height: AppSpacing.sm),
                    BarLabels(labels: bars.map((bar) => bar.label).toList()),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _ChartCard(
                title: 'Категории задач',
                child: const CategoryDonut(segments: statsCategorySegments),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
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
