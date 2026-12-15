import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/primary_button.dart';

class ShopEmptyState extends StatelessWidget {
  const ShopEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: AppSpacing.xxl),
        Image.asset(
          'assets/images/illustrations/shop_chest.png',
          width: 250,
          height: 250,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
        ),
        const SizedBox(height: AppSpacing.xxl),
        const Text(
          'Пока у тебя нет\nнаград в магазине',
          style: AppTypography.screenTitle,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.md),
        const Text(
          'Выполняй задачи и зарабатывай монеты,\nчтобы купить что-то классное!',
          style: AppTypography.stubCaption,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xxl),
        PrimaryButton(
          label: 'Вернуться на главную',
          onPressed: () => context.go('/home'),
        ),
      ],
    );
  }
}
