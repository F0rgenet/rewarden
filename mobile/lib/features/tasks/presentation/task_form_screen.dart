import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_scaffold.dart';
import '../domain/recurrence_data.dart';
import '../domain/task_fixture.dart';
import 'widgets/category_picker.dart';
import 'widgets/date_sheet.dart';
import 'widgets/field_button.dart';
import 'widgets/recurrence_sheet.dart';
import 'widgets/reward_stepper.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.initial});

  static const _categories = TaskCategory.values;

  final TaskFixture? initial;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  late final TextEditingController _titleController = TextEditingController(
    text: widget.initial?.title,
  );
  late final TextEditingController _descriptionController =
      TextEditingController(text: widget.initial?.description);

  bool get _isEditing => widget.initial != null;

  late TaskCategory _category =
      widget.initial?.category ?? TaskFormScreen._categories.first;
  late int _reward = widget.initial?.rewardCoins ?? 50;
  late DateTime _date = widget.initial?.date ?? DateTime.now();
  RecurrenceData _recurrence = const RecurrenceData();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenScaffold(
      title: _isEditing ? 'Редактировать задачу' : 'Новая задача',
      action: _isEditing ? _DeleteButton(onConfirm: _confirmDelete) : null,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              label: 'Название задачи',
              hint: 'Сделать лабораторную',
              controller: _titleController,
            ),
            const SizedBox(height: AppSpacing.xl),
            const Text('Категория', style: AppTypography.fieldLabel),
            const SizedBox(height: AppSpacing.md),
            CategoryPicker(
              categories: TaskFormScreen._categories,
              selected: _category,
              onSelect: (category) => setState(() => _category = category),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              label: 'Описание (необязательно)',
              hint: 'Например, «к 18:00…»',
              controller: _descriptionController,
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.xl),
            const Text('Награда', style: AppTypography.fieldLabel),
            const SizedBox(height: AppSpacing.md),
            RewardStepper(
              value: _reward,
              onChanged: (value) => setState(() => _reward = value),
            ),
            const SizedBox(height: AppSpacing.xl),
            FieldButton(
              icon: Icons.calendar_month_rounded,
              iconColor: AppColors.secondary,
              label: 'Дата',
              value: formatDateVerbose(_date),
              onTap: _pickDate,
            ),
            const SizedBox(height: AppSpacing.md),
            FieldButton(
              icon: Icons.repeat_rounded,
              iconColor: AppColors.secondary,
              label: 'Повторение',
              value: _recurrence.type.label,
              onTap: _pickRecurrence,
            ),
            const SizedBox(height: AppSpacing.xxl),
            PrimaryButton(
              label: _isEditing ? 'Сохранить изменения' : 'Создать задачу',
              onPressed: () => context.pop(),
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDateSheet(context: context, initial: _date);
    if (picked == null || !mounted) {
      return;
    }
    setState(() => _date = picked);
  }

  Future<void> _pickRecurrence() async {
    final picked = await showRecurrenceSheet(
      context: context,
      initial: _recurrence,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() => _recurrence = picked);
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Удалить задачу?', style: AppTypography.stubTitle),
        content: const Text(
          'Задача будет удалена безвозвратно.',
          style: AppTypography.stubCaption,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Отмена',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Удалить',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.pop();
    }
  }
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.onConfirm});

  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onConfirm,
      icon: const Icon(
        Icons.delete_outline_rounded,
        size: 24,
        color: AppColors.error,
      ),
    );
  }
}
