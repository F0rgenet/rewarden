import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/coin_icon.dart';
import '../../domain/task_fixture.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({super.key, required this.task, required this.onTap});

  final TaskFixture task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            _TaskCheckbox(isDone: task.isDone),
            const SizedBox(width: 14),
            Expanded(
              child: Text(task.title, style: AppTypography.cardTitle),
            ),
            const SizedBox(width: AppSpacing.md),
            Text('+${task.rewardCoins}', style: AppTypography.reward),
            const SizedBox(width: AppSpacing.sm),
            const CoinIcon(size: 18),
          ],
        ),
      ),
    );
  }
}

class _TaskCheckbox extends StatelessWidget {
  const _TaskCheckbox({required this.isDone});

  final bool isDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDone ? AppColors.success : Colors.transparent,
        border: Border.all(
          color: isDone ? AppColors.successDeep : AppColors.border,
          width: 2,
        ),
      ),
      child: isDone
          ? const Icon(
              Icons.check_rounded,
              size: 16,
              color: AppColors.onPrimary,
            )
          : null,
    );
  }
}
