import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/primary_button.dart';

Future<void> showStreakCelebrationSheet({
  required BuildContext context,
  required int streakDays,
}) {
  return showAppSheet(
    context: context,
    builder: (_) => _StreakCelebrationSheet(streakDays: streakDays),
  );
}

class _StreakCelebrationSheet extends StatelessWidget {
  const _StreakCelebrationSheet({required this.streakDays});

  final int streakDays;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 260,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.2),
                  colors: [
                    AppColors.secondary.withValues(alpha: 0.4),
                    AppColors.primary.withValues(alpha: 0.12),
                    Colors.transparent,
                  ],
                  stops: const [0, 0.6, 1],
                ),
              ),
            ),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  'assets/images/den_main.png',
                  height: 180,
                  fit: BoxFit.contain,
                ),
                Positioned(
                  top: 0,
                  right: AppSpacing.xxl,
                  child: Icon(
                    Icons.celebration_rounded,
                    size: 28,
                    color: AppColors.gold.withValues(alpha: 0.9),
                  ),
                ),
                Positioned(
                  top: 24,
                  left: AppSpacing.xxl,
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 22,
                    color: AppColors.secondary.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const Center(
              child: Text('Серия дней!', style: AppTypography.screenTitle),
            ),
            const SizedBox(height: AppSpacing.sm),
            Center(
              child: ShaderMask(
                shaderCallback: AppColors.goldGradient.createShader,
                child: Text(
                  '$streakDays дней',
                  style: AppTypography.screenTitle.copyWith(
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Center(
              child: Text(
                'Продолжай в том же духе!',
                style: AppTypography.stubCaption,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            PrimaryButton(
              label: 'Отлично!',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ],
    );
  }
}
