import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/coin_badge.dart';
import '../../../../core/theme/app_typography.dart';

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
          child: Text(
            'Привет,\n$userName!',
            style: AppTypography.greeting,
          ),
        ),
        const SizedBox(width: 12),
        CoinBadge(amount: coinsBalance),
      ],
    );
  }
}
