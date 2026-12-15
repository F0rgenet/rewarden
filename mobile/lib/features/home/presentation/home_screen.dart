import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../wallet/presentation/controllers/balance_controller.dart';
import '../../tasks/presentation/controllers/today_tasks_controller.dart';
import 'widgets/den_banner.dart';
import 'widgets/home_header.dart';
import 'widgets/streak_card.dart';
import 'widgets/streak_sheet.dart';
import 'widgets/tasks_panel.dart';

const _stubUserName = 'Павел';
const _stubStreakDays = 7;
const _stubLastActivity = 'Вчера';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(todayTasksProvider);
    final balance = ref.watch(coinsBalanceProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeader(userName: _stubUserName, coinsBalance: balance),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  const DenBanner(),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: StreakCard(
                      streakDays: _stubStreakDays,
                      lastActivityLabel: _stubLastActivity,
                      onTap: () => showStreakCelebrationSheet(
                        context: context,
                        streakDays: _stubStreakDays,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              TasksPanel(
                tasks: tasks,
                onToggle: (index) =>
                    ref.read(todayTasksProvider.notifier).toggle(index),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}
