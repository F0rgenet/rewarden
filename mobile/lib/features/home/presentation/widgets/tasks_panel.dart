import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../tasks/domain/task_fixture.dart';
import 'task_tile.dart';

class TasksPanel extends StatelessWidget {
  const TasksPanel({super.key, required this.tasks, required this.onToggle});

  final List<TaskFixture> tasks;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final doneCount = tasks.where((task) => task.isDone).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Сегодня', style: AppTypography.sectionTitle),
            const Spacer(),
            _CounterPill(done: doneCount, total: tasks.length),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            children: [
              for (final (index, task) in tasks.indexed)
                TaskTile(
                  task: task,
                  onToggle: () => onToggle(index),
                  onOpen: () => context.push('/tasks/edit', extra: task),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        PrimaryButton(
          label: 'Добавить задачу',
          icon: Icons.add_rounded,
          onPressed: () => context.push('/tasks/new'),
        ),
      ],
    );
  }
}

class _CounterPill extends StatelessWidget {
  const _CounterPill({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text.rich(
        TextSpan(
          text: '$done / $total ',
          style: AppTypography.counterPill,
          children: [
            TextSpan(text: 'задач', style: AppTypography.counterPillMuted),
          ],
        ),
      ),
    );
  }
}
