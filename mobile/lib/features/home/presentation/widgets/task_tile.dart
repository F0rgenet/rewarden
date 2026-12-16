import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/coin_icon.dart';
import '../../../tasks/domain/task.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.entry,
    required this.onToggle,
    required this.onOpen,
  });

  final TodayTask entry;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final task = entry.task;

    return InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.sm,
          AppSpacing.xs,
          AppSpacing.lg,
          AppSpacing.xs,
        ),
        child: Row(
          children: [
            // Расширенная зона клика (48x48 px) вокруг чекбокса
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onToggle,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(child: _TaskCheckbox(isDone: entry.isDone)),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(child: Text(task.title, style: AppTypography.cardTitle)),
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
