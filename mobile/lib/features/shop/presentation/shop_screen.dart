import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/coin_formatter.dart';
import '../../../shared/widgets/app_error.dart';
import '../../../shared/widgets/coin_icon.dart';
import '../../wallet/presentation/controllers/wallet_controller.dart';
import 'controllers/rewards_controller.dart';
import '../domain/reward.dart';
import 'widgets/category_filter_chips.dart';
import 'widgets/reward_card.dart';
import 'widgets/shop_banner.dart';
import 'widgets/shop_empty_state.dart';

class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  RewardCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final wallet = ref.watch(walletProvider);
    final rewards = ref.watch(rewardsProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('Магазин', style: AppTypography.screenTitle),
                  const Spacer(),
                  _BalancePill(
                    amount: wallet.asData?.value.coinsBalance ?? 0,
                    onAddTap: () => context.push('/rewards/new'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              const ShopBanner(),
              const SizedBox(height: AppSpacing.xl),
              CategoryFilterChips(
                selected: _filter,
                onSelect: (category) => setState(() => _filter = category),
              ),
              const SizedBox(height: AppSpacing.lg),
              rewards.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.xxl),
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                ),
                error: (error, stackTrace) => AppError(error),
                data: (items) {
                  final filtered = _filter == null
                      ? items
                      : items.where((r) => r.category == _filter).toList();
                  if (filtered.isEmpty) {
                    return const ShopEmptyState();
                  }
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filtered.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: AppSpacing.md,
                          crossAxisSpacing: AppSpacing.md,
                          childAspectRatio: 0.72,
                        ),
                    itemBuilder: (context, index) =>
                        RewardCard(reward: filtered[index]),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

class _BalancePill extends StatelessWidget {
  const _BalancePill({required this.amount, required this.onAddTap});

  final int amount;
  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 7, AppSpacing.xs, 7),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CoinIcon(size: 20),
          const SizedBox(width: AppSpacing.sm),
          Text(formatCoins(amount), style: AppTypography.balance),
          const SizedBox(width: AppSpacing.sm),
          GestureDetector(
            onTap: onAddTap,
            child: Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 18,
                color: AppColors.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
