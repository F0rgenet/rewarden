import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/task.dart';

extension TaskCategoryIcons on TaskCategory {
  IconData get icon => switch (this) {
    TaskCategory.study => Icons.school_rounded,
    TaskCategory.work => Icons.work_rounded,
    TaskCategory.sport => Icons.fitness_center_rounded,
    TaskCategory.other => Icons.more_horiz_rounded,
  };
}

class CategoryPicker extends StatelessWidget {
  const CategoryPicker({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelect,
  });

  final List<TaskCategory> categories;
  final TaskCategory selected;
  final ValueChanged<TaskCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final category in categories)
          Expanded(
            child: _CategoryChip(
              category: category,
              selected: category == selected,
              onTap: () => onSelect(category),
            ),
          ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final TaskCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: selected ? AppColors.secondary : AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.badge + 2),
              border: Border.all(
                color: selected ? Colors.transparent : AppColors.hairline,
              ),
            ),
            child: Icon(
              category.icon,
              size: 24,
              color: selected ? AppColors.onPrimary : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            category.label,
            style: AppTypography.caption.copyWith(
              color: selected ? AppColors.textPrimary : null,
              fontWeight: selected ? FontWeight.w600 : null,
            ),
          ),
        ],
      ),
    );
  }
}
