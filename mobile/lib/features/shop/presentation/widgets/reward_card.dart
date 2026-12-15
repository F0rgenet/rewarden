import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/coin_icon.dart';
import '../../../wallet/presentation/controllers/wallet_controller.dart';
import '../../domain/reward.dart';
import '../controllers/rewards_controller.dart';
import '../../data/rewards_repository.dart';

extension RewardCategoryView on RewardCategory {
  String get label => switch (this) {
    RewardCategory.drinks => 'Напитки',
    RewardCategory.entertainment => 'Развлечения',
    RewardCategory.shopping => 'Покупки',
    RewardCategory.other => 'Другое',
  };

  IconData get icon => switch (this) {
    RewardCategory.drinks => Icons.local_cafe_rounded,
    RewardCategory.entertainment => Icons.headphones_rounded,
    RewardCategory.shopping => Icons.shopping_bag_rounded,
    RewardCategory.other => Icons.auto_awesome_rounded,
  };

  Color get accent => switch (this) {
    RewardCategory.drinks => AppColors.primary,
    RewardCategory.entertainment => AppColors.secondary,
    RewardCategory.shopping => AppColors.success,
    RewardCategory.other => AppColors.error,
  };

  Color get accentDeep => switch (this) {
    RewardCategory.drinks => const Color(0xFF8A4A22),
    RewardCategory.entertainment => const Color(0xFF4B356E),
    RewardCategory.shopping => const Color(0xFF275B43),
    RewardCategory.other => const Color(0xFF6E3033),
  };
}

class RewardCard extends ConsumerWidget {
  const RewardCard({
    super.key,
    required this.reward,
    this.showBuyAction = true,
  });

  final Reward reward;
  final bool showBuyAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = reward.categoryOrDefault;

    return InkWell(
      onLongPress: () => _confirmDelete(context, ref),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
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
                child: reward.imageUrl != null
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            child: Opacity(
                              opacity: 0.9,
                              child: Image.asset(
                                'assets/images/reward_card_bg.jpg',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Image.network(
                              reward.imageUrl!,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.medium,
                              loadingBuilder: (context, child, progress) =>
                                  progress == null
                                  ? child
                                  : const Center(
                                      child: SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: AppColors.gold,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      )
                    : Stack(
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
            if (showBuyAction) _BuyButton(reward: reward),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Удалить награду?', style: AppTypography.stubTitle),
        content: Text(
          '«${reward.title}» исчезнет из магазина.\nИстория покупок сохранится.',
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
              'Удалить',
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
          .read(rewardsRepositoryProvider)
          .delete(reward.id, imagePath: reward.imagePath);
      ref.invalidate(rewardsProvider);
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: AppColors.successDeep,
          content: Text(
            'Награда «${reward.title}» удалена',
            style: AppTypography.fieldValue,
          ),
        ),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text(
            'Не удалось удалить награду',
            style: AppTypography.fieldValue,
          ),
        ),
      );
    }
  }
}

class _BuyButton extends ConsumerWidget {
  const _BuyButton({required this.reward});

  final Reward reward;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 34,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _purchase(context, ref),
            borderRadius: BorderRadius.circular(AppRadius.pill),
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
        ),
      ),
    );
  }

  Future<void> _purchase(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(rewardsRepositoryProvider).purchase(reward.id);
      ref.invalidate(rewardsProvider);
      ref.invalidate(walletProvider);
      ref.invalidate(operationsProvider);
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: AppColors.successDeep,
          content: Text(
            'Куплено: ${reward.title}!',
            style: AppTypography.fieldValue,
          ),
        ),
      );
    } catch (error) {
      final message = error.toString().toLowerCase().contains('insufficient')
          ? 'Не хватает монет — выполняй задачи!'
          : 'Покупка не прошла — проверь соединение';
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text(message, style: AppTypography.fieldValue),
        ),
      );
    }
  }
}
