import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/coin_icon.dart';

class StreakCard extends StatelessWidget {
  const StreakCard({
    super.key,
    required this.streakDays,
    required this.lastActivityLabel,
  });

  final int streakDays;
  final String lastActivityLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          const _FireBadge(),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Серия дней', style: AppTypography.cardTitle),
                const SizedBox(height: 3),
                Text(lastActivityLabel, style: AppTypography.caption),
              ],
            ),
          ),
          const CoinIcon(size: 18),
          const SizedBox(width: 6),
          Text('$streakDays дней', style: AppTypography.cardValue),
          const SizedBox(width: 6),
          const Icon(
            Icons.chevron_right_rounded,
            size: 22,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}

class _FireBadge extends StatelessWidget {
  const _FireBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        gradient: AppColors.fireGradient,
        borderRadius: BorderRadius.circular(AppRadius.badge),
      ),
      child: const Icon(
        Icons.local_fire_department_rounded,
        size: 24,
        color: AppColors.flame,
      ),
    );
  }
}
