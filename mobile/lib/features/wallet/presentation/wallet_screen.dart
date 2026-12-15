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
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_scaffold.dart';
import '../../settings/presentation/controllers/profile_controller.dart';
import 'controllers/wallet_controller.dart';
import 'widgets/balance_card.dart';
import 'widgets/operation_tile.dart';

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider);
    final operations = ref.watch(operationsProvider(limit: 4));
    final rate = ref.watch(coinsPerRubleProvider);
    final info = wallet.asData?.value;
    final rateValue = rate.asData?.value ?? 10;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('Кошелёк', style: AppTypography.screenTitle),
                  const Spacer(),
                  GearButton(onTap: () => context.push('/settings')),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              if (info != null) ...[
                Row(
                  children: [
                    Expanded(
                      child: BalanceCard(
                        iconBuilder: (_) => const CoinRoundel(),
                        value: formatCoins(info.coinsBalance),
                        caption:
                            '= ${(info.coinsBalance / rateValue).toStringAsFixed(0)} \u20BD',
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: BalanceCard(
                        iconBuilder: WalletScreen.rubleRoundelBuilder,
                        value: '${info.moneyBalance.toStringAsFixed(0)} \u20BD',
                        caption: 'Денежный баланс',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: Text(
                    'Конвертировано ${info.totalConverted.toStringAsFixed(0)} \u20BD · '
                    'Расходы ${info.totalExpenses.toStringAsFixed(0)} \u20BD',
                    style: AppTypography.caption,
                  ),
                ),
              ] else
                wallet.when(
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  error: (error, stackTrace) => AppError(error),
                  data: (_) => const SizedBox.shrink(),
                ),
              const SizedBox(height: AppSpacing.xl),
              _ConvertButton(onTap: () => context.push('/wallet/convert')),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: 'Добавить расход',
                icon: Icons.add_rounded,
                onPressed: () => context.push('/wallet/expense'),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Row(
                children: [
                  const Text(
                    'Последние операции',
                    style: AppTypography.subsectionTitle,
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => context.push('/wallet/history'),
                    child: const Text('Все', style: AppTypography.link),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              operations.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                error: (error, stackTrace) => AppError(error),
                data: (items) {
                  if (items.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                      child: Center(
                        child: Text(
                          'Операций пока нет',
                          style: AppTypography.caption,
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final operation in items.take(4))
                        OperationTile(operation: operation),
                    ],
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

  static Widget rubleRoundelBuilder(BuildContext context) =>
      const RubleRoundel();
}

class _ConvertButton extends StatelessWidget {
  const _ConvertButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppColors.purpleGradient,
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.button),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CoinIcon(size: 20),
                const SizedBox(width: AppSpacing.sm),
                Text('Конвертировать монеты', style: AppTypography.button),
                const SizedBox(width: AppSpacing.sm),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 20,
                  color: AppColors.onPrimary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
