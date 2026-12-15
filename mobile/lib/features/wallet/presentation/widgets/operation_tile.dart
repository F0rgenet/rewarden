import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/coin_formatter.dart';
import '../../../../shared/widgets/coin_icon.dart';
import '../../domain/operation_fixture.dart';

class OperationTile extends StatelessWidget {
  const OperationTile({super.key, required this.operation});

  final OperationFixture operation;

  @override
  Widget build(BuildContext context) {
    final type = operation.type;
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
              color: type.accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppRadius.badge),
            ),
            child: Icon(type.icon, size: 22, color: type.accent),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(operation.title, style: AppTypography.cardTitle),
                const SizedBox(height: 2),
                Text(operation.dateLabel, style: AppTypography.caption),
              ],
            ),
          ),
          Text(
            '$sign${formatCoins(operation.amount.abs())}',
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
