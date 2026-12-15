import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_error.dart';
import '../../settings/presentation/controllers/profile_controller.dart';
import '../../wallet/presentation/controllers/wallet_controller.dart';
import '../../stats/presentation/controllers/stats_controller.dart';
import '../../tasks/presentation/controllers/today_tasks_controller.dart';
import 'widgets/den_banner.dart';
import 'widgets/home_header.dart';
import 'widgets/streak_card.dart';
import 'widgets/streak_sheet.dart';
import 'widgets/tasks_panel.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final wallet = ref.watch(walletProvider);
    final streak = ref.watch(streakProvider);
    final tasks = ref.watch(todayTasksProvider);

    final streakInfo = streak.asData?.value;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeader(
                userName: profile.asData?.value.displayName ?? '…',
                coinsBalance: wallet.asData?.value.coinsBalance ?? 0,
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  const DenBanner(),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: StreakCard(
                      streakDays: streakInfo?.currentStreak ?? 0,
                      lastActivityLabel: streakInfo == null
                          ? ''
                          : 'Рекорд: ${streakInfo.longestStreak} дн.',
                      onTap: streakInfo == null
                          ? null
                          : () => showStreakCelebrationSheet(
                              context: context,
                              streakDays: streakInfo.currentStreak,
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              tasks.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.xxl),
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                ),
                error: (error, stackTrace) => AppError(error),
                data: (entries) => TasksPanel(entries: entries),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}
