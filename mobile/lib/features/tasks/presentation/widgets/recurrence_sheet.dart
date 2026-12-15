import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/app_sheet.dart';
import 'date_sheet.dart';
import '../../domain/recurrence_data.dart';

const _weekdayLabels = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

Future<RecurrenceData?> showRecurrenceSheet({
  required BuildContext context,
  required RecurrenceData initial,
}) {
  return showAppSheet<RecurrenceData>(
    context: context,
    builder: (_) => _RecurrenceSheet(initial: initial),
  );
}

class _RecurrenceSheet extends StatefulWidget {
  const _RecurrenceSheet({required this.initial});

  final RecurrenceData initial;

  @override
  State<_RecurrenceSheet> createState() => _RecurrenceSheetState();
}

class _RecurrenceSheetState extends State<_RecurrenceSheet> {
  late RecurrenceData _data = widget.initial;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final type in RecurrenceType.values)
          _TypeTile(
            label: type.label,
            selected: _data.type == type,
            onTap: () => setState(
              () => _data = RecurrenceData(
                type: type,
                weekdays: type == RecurrenceType.weekly
                    ? _data.weekdays
                    : const {},
                endDate: _data.endDate,
              ),
            ),
          ),
        if (_data.type == RecurrenceType.weekly) ...[
          const SizedBox(height: AppSpacing.md),
          const Text('Дни недели', style: AppTypography.fieldLabel),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              for (var i = 0; i < _weekdayLabels.length; i++)
                _WeekdayChip(
                  label: _weekdayLabels[i],
                  selected: _data.weekdays.contains(i + 1),
                  onTap: () => _toggleWeekday(i + 1),
                ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        _EndDateRow(
          endDate: _data.endDate,
          onTap: _pickEndDate,
          onClear: _data.endDate == null
              ? null
              : () => setState(
                  () => _data = RecurrenceData(
                    type: _data.type,
                    weekdays: _data.weekdays,
                  ),
                ),
        ),
        const SizedBox(height: AppSpacing.xl),
        _ApplyButton(onTap: () => Navigator.of(context).pop(_data)),
      ],
    );
  }

  void _toggleWeekday(int weekday) {
    final weekdays = Set.of(_data.weekdays);
    if (!weekdays.remove(weekday)) {
      weekdays.add(weekday);
    }
    setState(() {
      _data = RecurrenceData(
        type: _data.type,
        weekdays: weekdays,
        endDate: _data.endDate,
      );
    });
  }

  Future<void> _pickEndDate() async {
    final picked = await showDateSheet(
      context: context,
      initial: _data.endDate ?? DateTime.now(),
    );
    if (picked == null) {
      return;
    }
    setState(() {
      _data = RecurrenceData(
        type: _data.type,
        weekdays: _data.weekdays,
        endDate: picked,
      );
    });
  }
}

class _TypeTile extends StatelessWidget {
  const _TypeTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.narrow),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 22,
              color: selected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.md),
            Text(
              label,
              style: AppTypography.fieldValue.copyWith(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekdayChip extends StatelessWidget {
  const _WeekdayChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(right: AppSpacing.xs),
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: selected ? AppColors.primaryGradient : null,
            color: selected ? null : AppColors.surfaceHigh,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: AppTypography.fieldValue.copyWith(
              color: selected ? AppColors.onPrimary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _EndDateRow extends StatelessWidget {
  const _EndDateRow({
    required this.endDate,
    required this.onTap,
    required this.onClear,
  });

  final DateTime? endDate;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceHigh,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  endDate == null
                      ? 'Окончание — не выбрано'
                      : 'До ${formatDateVerbose(endDate!)}',
                  style: AppTypography.fieldValue.copyWith(
                    color: endDate == null ? AppColors.textSecondary : null,
                  ),
                ),
              ),
              if (onClear != null)
                GestureDetector(
                  onTap: onClear,
                  child: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                )
              else
                const Icon(
                  Icons.calendar_month_rounded,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ApplyButton extends StatelessWidget {
  const _ApplyButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.button),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.button),
          child: Ink(
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(AppRadius.button),
            ),
            child: const Center(
              child: Text(
                'Готово',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
