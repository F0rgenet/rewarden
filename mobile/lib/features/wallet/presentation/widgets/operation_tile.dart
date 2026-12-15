import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/coin_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/coin_icon.dart';
import '../../domain/operation.dart';
import '../controllers/wallet_controller.dart';
import '../../data/wallet_repository.dart';

extension OperationTypeView on OperationType {
  IconData get icon => switch (this) {
    OperationType.taskReward => Icons.task_alt_rounded,
    OperationType.taskRewardReversal => Icons.replay_rounded,
    OperationType.rewardPurchase => Icons.card_giftcard_rounded,
    OperationType.conversion => Icons.sync_rounded,
    OperationType.expense => Icons.shopping_cart_rounded,
    OperationType.expenseRefund => Icons.replay_rounded,
  };

  Color get accent => switch (this) {
    OperationType.taskReward => AppColors.gold,
    OperationType.taskRewardReversal => AppColors.textSecondary,
    OperationType.rewardPurchase => AppColors.secondary,
    OperationType.conversion => AppColors.success,
    OperationType.expense => AppColors.error,
    OperationType.expenseRefund => AppColors.success,
  };
}

class OperationTile extends ConsumerWidget {
  const OperationTile({super.key, required this.operation});

  final Operation operation;

  bool get _isCancellableExpense =>
      operation.type == OperationType.expense && !operation.isPositive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCoins = operation.currency == OperationCurrency.coins;
    final sign = operation.isPositive ? '+' : '\u2212';
    final amountStyle = AppTypography.reward.copyWith(
      color: isCoins
          ? AppColors.gold
          : operation.isPositive
          ? AppColors.success
          : AppColors.error,
    );

    return InkWell(
      onLongPress: _isCancellableExpense
          ? () => _confirmCancel(context, ref)
          : null,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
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
                  Row(
                    children: [
                      Text(
                        formatDateWithTime(operation.createdAt),
                        style: AppTypography.caption,
                      ),
                      if (_isCancellableExpense) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Icon(
                          Icons.touch_app_rounded,
                          size: 12,
                          color: AppColors.textSecondary.withValues(alpha: 0.7),
                        ),
                      ],
                    ],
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
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Отменить расход?', style: AppTypography.stubTitle),
        content: Text(
          '«${operation.description}» на '
          '${operation.amount.abs().toStringAsFixed(0)} \u20BD вернётся в '
          'денежный баланс.',
          style: AppTypography.stubCaption,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Отмена',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Отменить расход',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(walletRepositoryProvider)
          .cancelExpense(transactionId: operation.id);
      ref.invalidate(walletProvider);
      ref.invalidate(operationsProvider);
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: AppColors.successDeep,
          content: Text(
            'Расход «${operation.description}» отменён — деньги вернулись',
            style: AppTypography.fieldValue,
          ),
        ),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text(
            'Не удалось отменить расход',
            style: AppTypography.fieldValue,
          ),
        ),
      );
    }
  }
}
