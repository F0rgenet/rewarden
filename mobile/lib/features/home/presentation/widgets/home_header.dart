import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/coin_badge.dart';
import '../../../../shared/widgets/screen_scaffold.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.userName,
    required this.coinsBalance,
  });

  final String userName;
  final int coinsBalance;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text('Привет,\n$userName!', style: AppTypography.greeting),
        ),
        const SizedBox(width: AppSpacing.md),
        CoinBadge(amount: coinsBalance, onTap: () => context.go('/wallet')),
        const SizedBox(width: AppSpacing.sm),
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: GearButton(onTap: () => context.push('/settings')),
        ),
      ],
    );
  }
}
