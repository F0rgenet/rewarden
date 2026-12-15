import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/coin_icon.dart';
import '../../domain/reward_fixture.dart';

class RewardCard extends StatelessWidget {
  const RewardCard({super.key, required this.reward});

  final RewardFixture reward;

  @override
  Widget build(BuildContext context) {
    final category = reward.category;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    category.accent.withValues(alpha: 0.3),
                    category.accentDeep,
                  ],
                ),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(category.icon, size: 56, color: category.accent),
                  Positioned(
                    top: AppSpacing.sm,
                    right: AppSpacing.sm,
                    child: Icon(
                      Icons.star_rounded,
                      size: 14,
                      color: AppColors.gold.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(
              reward.title,
              style: AppTypography.cardTitle.copyWith(fontSize: 14),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Row(
              children: [
                const CoinIcon(size: 16),
                const SizedBox(width: 4),
                Text(
                  '${reward.priceCoins}',
                  style: AppTypography.cardValue.copyWith(fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const _BuyButton(),
        ],
      ),
    );
  }
}

class _BuyButton extends StatelessWidget {
  const _BuyButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: const Center(
          child: Text(
            'Купить',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.onPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
