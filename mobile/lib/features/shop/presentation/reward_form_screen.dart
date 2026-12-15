import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/illustration_placeholder.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_scaffold.dart';
import '../domain/reward_fixture.dart';

enum _GenerationPhase { idle, prompting, rendering, done }

class RewardFormScreen extends StatefulWidget {
  const RewardFormScreen({super.key});

  @override
  State<RewardFormScreen> createState() => _RewardFormScreenState();
}

class _RewardFormScreenState extends State<RewardFormScreen> {
  RewardCategory _category = RewardCategory.drinks;
  int _price = 100;
  _GenerationPhase _phase = _GenerationPhase.idle;
  Timer? _phaseTimer;

  @override
  void dispose() {
    _phaseTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return switch (_phase) {
      _GenerationPhase.idle => _buildForm(),
      _GenerationPhase.prompting ||
      _GenerationPhase.rendering => _buildGeneration(),
      _GenerationPhase.done => _buildPreview(),
    };
  }

  Widget _buildForm() {
    return ScreenScaffold(
      title: 'Новая награда',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppTextField(label: 'Название награды', hint: 'Red Bull'),
            const SizedBox(height: AppSpacing.xl),
            const AppTextField(
              label: 'Описание (необязательно)',
              hint: 'Например, «холодная, из магазина»',
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.xl),
            const Text('Категория', style: AppTypography.fieldLabel),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final category in RewardCategory.values)
                  _CategoryOption(
                    category: category,
                    selected: category == _category,
                    onTap: () => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            const Text('Стоимость', style: AppTypography.fieldLabel),
            const SizedBox(height: AppSpacing.md),
            _PriceStepper(
              value: _price,
              onChanged: (value) => setState(() => _price = value),
            ),
            const SizedBox(height: AppSpacing.xxl),
            PrimaryButton(
              label: 'Сгенерировать изображение',
              icon: Icons.auto_awesome_rounded,
              onPressed: _startGeneration,
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }

  void _startGeneration() {
    setState(() => _phase = _GenerationPhase.prompting);
    _phaseTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) {
        return;
      }
      setState(() => _phase = _GenerationPhase.rendering);
      _phaseTimer = Timer(const Duration(seconds: 3), () {
        if (!mounted) {
          return;
        }
        setState(() => _phase = _GenerationPhase.done);
      });
    });
  }

  Widget _buildGeneration() {
    final isPrompting = _phase == _GenerationPhase.prompting;

    return ScreenScaffold(
      title: 'Генерация изображения',
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const IllustrationPlaceholder(
              art: PlaceholderArt.generation,
              size: 150,
            ),
            const SizedBox(height: AppSpacing.xxl),
            _GenerationStep(
              label: 'Придумываем промпт…',
              state: isPrompting ? _StepState.active : _StepState.done,
            ),
            const SizedBox(height: AppSpacing.md),
            _GenerationStep(
              label: 'Рисуем изображение…',
              state: isPrompting ? _StepState.pending : _StepState.active,
            ),
            const SizedBox(height: AppSpacing.lg),
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview() {
    return ScreenScaffold(
      title: 'Предпросмотр',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PreviewCanvas(category: _category),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Награда «${_category.label}» готова',
                    style: AppTypography.cardTitle,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Изображение будет сохранено вместе с наградой',
                    style: AppTypography.caption,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          PrimaryButton(
            label: 'Сохранить награду',
            onPressed: () => context.pop(),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: 'Сгенерировать заново',
            onPressed: _startGeneration,
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

enum _StepState { pending, active, done }

class _GenerationStep extends StatelessWidget {
  const _GenerationStep({required this.label, required this.state});

  final String label;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (state) {
      _StepState.pending => (Icons.schedule_rounded, AppColors.textSecondary),
      _StepState.active => (Icons.auto_awesome_rounded, AppColors.secondary),
      _StepState.done => (Icons.check_circle_rounded, AppColors.success),
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: AppSpacing.sm),
        Text(label, style: AppTypography.fieldValue),
      ],
    );
  }
}

class _CategoryOption extends StatelessWidget {
  const _CategoryOption({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final RewardCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.purpleGradient : null,
          color: selected ? null : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              category.icon,
              size: 18,
              color: selected ? AppColors.onPrimary : category.accent,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              category.label,
              style: AppTypography.fieldValue.copyWith(
                color: selected ? AppColors.onPrimary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceStepper extends StatelessWidget {
  const _PriceStepper({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        children: [
          Text('$value', style: AppTypography.screenTitle),
          const SizedBox(width: AppSpacing.sm),
          const Icon(
            Icons.monetization_on_rounded,
            size: 20,
            color: AppColors.gold,
          ),
          const Spacer(),
          _RoundStep(
            icon: Icons.remove_rounded,
            onTap: value > 10 ? () => onChanged(value - 10) : null,
          ),
          const SizedBox(width: AppSpacing.md),
          _RoundStep(
            icon: Icons.add_rounded,
            onTap: () => onChanged(value + 10),
          ),
        ],
      ),
    );
  }
}

class _RoundStep extends StatelessWidget {
  const _RoundStep({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceHigh,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 20, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

class _PreviewCanvas extends StatelessWidget {
  const _PreviewCanvas({required this.category});

  final RewardCategory category;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      height: 220,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            category.accentDeep.withValues(alpha: 0.9),
            AppColors.surface,
          ],
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Icon(category.icon, size: 96, color: category.accent),
    );
  }
}
