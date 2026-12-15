import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/coin_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/coin_icon.dart';
import '../../domain/operation.dart';

extension OperationTypeView on OperationType {
  IconData get icon => switch (this) {
    OperationType.taskReward => Icons.task_alt_rounded,
    OperationType.taskRewardReversal => Icons.replay_rounded,
    OperationType.rewardPurchase => Icons.card_giftcard_rounded,
    OperationType.conversion => Icons.sync_rounded,
    OperationType.expense => Icons.shopping_cart_rounded,
  };

  Color get accent => switch (this) {
    OperationType.taskReward => AppColors.gold,
    OperationType.taskRewardReversal => AppColors.textSecondary,
    OperationType.rewardPurchase => AppColors.secondary,
    OperationType.conversion => AppColors.success,
    OperationType.expense => AppColors.error,
  };
}

class OperationTile extends StatelessWidget {
  const OperationTile({super.key, required this.operation});

  final Operation operation;

  @override
  Widget build(BuildContext context) {
    final isCoins = operation.currency == OperationCurrency.coins;
    final sign = operation.isPositive ? '+' : '\u2212';
    final amountStyle = AppTypography.reward.copyWith(
      color: isCoins
          ? AppColors.gold
          : operation.isPositive
          ? AppColors.success
          : AppColors.error,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: operation.type.accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppRadius.badge),
            ),
            child: Icon(
              operation.type.icon,
              size: 22,
              color: operation.type.accent,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(operation.description, style: AppTypography.cardTitle),
                const SizedBox(height: 2),
                Text(
                  formatDateWithTime(operation.createdAt),
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          Text(
            '$sign${formatCoins(operation.amount.abs().toInt())}',
            style: amountStyle,
          ),
          const SizedBox(width: 4),
          isCoins
              ? const CoinIcon(size: 15)
              : Text('\u20BD', style: amountStyle.copyWith(fontSize: 15)),
        ],
      ),
    );
  }
}
