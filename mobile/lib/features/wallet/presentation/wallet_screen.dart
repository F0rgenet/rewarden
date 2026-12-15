import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/coin_formatter.dart';
import '../../../shared/widgets/coin_icon.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_scaffold.dart';
import '../../../core/constants/app_config.dart';
import '../domain/operation_fixture.dart';
import 'widgets/balance_card.dart';
import 'widgets/operation_tile.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
              Row(
                children: [
                  Expanded(
                    child: BalanceCard(
                      iconBuilder: (_) => const CoinRoundel(),
                      value: formatCoins(stubCoinsBalance),
                      caption: '= ${stubCoinsBalance ~/ kCoinsPerRuble} \u20BD',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  const Expanded(
                    child: BalanceCard(
                      iconBuilder: WalletScreen.rubleRoundelBuilder,
                      value: '$stubMoneyBalance \u20BD',
                      caption: 'Денежный баланс',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: Text(
                  'Конвертировано $stubTotalConverted \u20BD · Расходы $stubTotalExpenses \u20BD',
                  style: AppTypography.caption,
                ),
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
              for (final operation in walletOperations)
                OperationTile(operation: operation),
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
