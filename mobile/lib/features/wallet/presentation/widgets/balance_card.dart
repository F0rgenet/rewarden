import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    this.icon,
    required this.iconBuilder,
    required this.value,
    required this.caption,
  });

  final IconData? icon;
  final WidgetBuilder? iconBuilder;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _roundel(),
          const SizedBox(height: AppSpacing.md),
          Text(value, style: AppTypography.screenTitle.copyWith(fontSize: 24)),
          const SizedBox(height: 2),
          Text(
            caption,
            style: AppTypography.caption.copyWith(fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _roundel() {
    if (iconBuilder != null) {
      return Builder(builder: iconBuilder!);
    }
    return Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(
        color: AppColors.surfaceHigh,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 20, color: AppColors.textPrimary),
    );
  }
}

class CoinRoundel extends StatelessWidget {
  const CoinRoundel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.monetization_on_rounded,
        size: 20,
        color: AppColors.goldDeep,
      ),
    );
  }
}

class RubleRoundel extends StatelessWidget {
  const RubleRoundel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(
        color: AppColors.successDeep,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.currency_ruble_rounded,
        size: 20,
        color: AppColors.success,
      ),
    );
  }
}
