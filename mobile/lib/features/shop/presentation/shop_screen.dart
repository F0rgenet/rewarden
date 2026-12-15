import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/coin_formatter.dart';
import '../../../shared/widgets/coin_icon.dart';
import '../../wallet/presentation/controllers/balance_controller.dart';
import '../domain/reward_fixture.dart';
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
    final balance = ref.watch(coinsBalanceProvider);
    final rewards = _filter == null
        ? shopRewards
        : shopRewards.where((reward) => reward.category == _filter).toList();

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
                    amount: balance,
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
              if (rewards.isEmpty)
                const ShopEmptyState()
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: rewards.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpacing.md,
                    crossAxisSpacing: AppSpacing.md,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (context, index) =>
                      RewardCard(reward: rewards[index]),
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
