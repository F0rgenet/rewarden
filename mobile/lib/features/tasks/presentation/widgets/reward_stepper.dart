import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/coin_icon.dart';

class RewardStepper extends StatelessWidget {
  const RewardStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.step = 5,
    this.minValue = 5,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int step;
  final int minValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 11,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CoinIcon(size: 20),
              const SizedBox(width: AppSpacing.sm),
              Text('$value', style: AppTypography.balance),
            ],
          ),
        ),
        const Spacer(),
        _StepButton(
          icon: Icons.remove_rounded,
          onTap: value > minValue ? () => onChanged(value - step) : null,
        ),
        const SizedBox(width: AppSpacing.md),
        _StepButton(
          icon: Icons.add_rounded,
          onTap: () => onChanged(value + step),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: onTap == null ? AppColors.surface : AppColors.surfaceHigh,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            icon,
            size: 22,
            color: onTap == null
                ? AppColors.textSecondary
                : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
