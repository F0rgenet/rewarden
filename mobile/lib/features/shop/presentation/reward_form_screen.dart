import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/supabase_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_text_field.dart';

import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_scaffold.dart';
import 'controllers/rewards_controller.dart';
import '../data/rewards_repository.dart';
import '../domain/reward.dart';
import 'widgets/reward_card.dart';

class RewardFormScreen extends ConsumerStatefulWidget {
  const RewardFormScreen({super.key});

  @override
  ConsumerState<RewardFormScreen> createState() => _RewardFormScreenState();
}

class _RewardFormScreenState extends ConsumerState<RewardFormScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController(text: '100');

  RewardCategory _category = RewardCategory.drinks;
  int _price = 100;
  bool _saving = false;
  String? _error;

  Reward? _created;
  String? _imageUrl;
  bool _generating = false;
  String? _generateError;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Введи название награды');
      return;
    }
    if (_price <= 0) {
      setState(() => _error = 'Стоимость должна быть больше нуля');
      return;
    }

    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      final created = await ref
          .read(rewardsRepositoryProvider)
          .create(
            title: title,
            description: _descriptionController.text.trim(),
            category: _category,
            priceCoins: _price,
          );
      ref.invalidate(rewardsProvider);
      setState(() {
        _created = created;
        _saving = false;
      });
    } catch (error) {
      setState(() {
        _error = 'Не удалось сохранить награду — проверь соединение';
        _saving = false;
      });
    }
  }

  Future<void> _generate() async {
    if (_generating || _created == null) {
      return;
    }
    setState(() {
      _generateError = null;
      _generating = true;
    });
    try {
      final response = await ref
          .read(supabaseClientProvider)
          .functions
          .invoke('generate-reward-image', body: {'reward_id': _created!.id});
      final data = response.data as Map<String, dynamic>?;
      final imagePath = data?['image_path'] as String?;
      if (imagePath == null || imagePath.isEmpty) {
        throw Exception(data?['error'] ?? 'Generation failed');
      }
      final updated = _created!.copyWith(imagePath: imagePath);
      final url = await ref.read(rewardsRepositoryProvider).signedUrl(updated);
      ref.invalidate(rewardsProvider);
      setState(() {
        _created = updated;
        _imageUrl = url;
        _generating = false;
      });
    } catch (error) {
      setState(() {
        _generateError = 'Не получилось сгенерировать — попробуй ещё раз';
        _generating = false;
      });
    }
  }

  Future<void> _done() async {
    ref.invalidate(rewardsProvider);
    if (mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScreenScaffold(
      title: 'Новая награда',
      child: _created == null ? _buildForm() : _buildCreated(),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(
              'Картинка для награды будет сгенерирована автоматически',
              style: AppTypography.caption,
            ),
          ),
          AppTextField(
            label: 'Название награды',
            hint: 'Наушники',
            controller: _titleController,
          ),
          const SizedBox(height: AppSpacing.xl),
          AppTextField(
            label: 'Описание (необязательно)',
            hint: 'Например, «проводные, с шумоподавлением»',
            controller: _descriptionController,
            maxLines: 2,
          ),
          const SizedBox(height: AppSpacing.xl),
          const Text('Категория', style: AppTypography.fieldLabel),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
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
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  hint: '100',
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  onChanged: (value) =>
                      setState(() => _price = int.tryParse(value) ?? 0),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              _PriceStepper(
                value: _price,
                onChanged: (value) {
                  setState(() => _price = value);
                  _priceController.text = '$value';
                },
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              _error!,
              style: AppTypography.caption.copyWith(color: AppColors.error),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          // Превью карточки как она появится в магазине
          _CardPreview(
            title: _titleController.text.trim().isEmpty
                ? 'Название'
                : _titleController.text.trim(),
            price: _price,
            category: _category,
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: _saving ? 'Сохраняем…' : 'Добавить награду',
            onPressed: _save,
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  Widget _buildCreated() {
    final reward = _created!.copyWith(imageUrl: _imageUrl);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Text(
              'Награда создана!',
              style: AppTypography.screenTitle.copyWith(fontSize: 22),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(height: 260, child: RewardCard(reward: reward)),
          const SizedBox(height: AppSpacing.lg),
          const Center(
            child: Text(
              'Сгенерируй картинку — предмет появится на градиентной карточке',
              style: AppTypography.caption,
              textAlign: TextAlign.center,
            ),
          ),
          if (_generateError != null) ...[
            const SizedBox(height: AppSpacing.md),
            Center(
              child: Text(
                _generateError!,
                style: AppTypography.caption.copyWith(color: AppColors.error),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          _generating
              ? const Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(color: AppColors.secondary),
                      SizedBox(height: AppSpacing.md),
                      Text(
                        'Рисуем награду…\nОбычно это занимает до минуты',
                        style: AppTypography.caption,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : PrimaryButton(
                  label: _imageUrl == null
                      ? 'Сгенерировать карточку'
                      : 'Сгенерировать заново',
                  onPressed: _generate,
                ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(label: 'Готово', onPressed: _done),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _RoundStep(
          icon: Icons.remove_rounded,
          onTap: value > 10 ? () => onChanged(value - 10) : null,
        ),
        const SizedBox(width: AppSpacing.md),
        _RoundStep(icon: Icons.add_rounded, onTap: () => onChanged(value + 10)),
      ],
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

class _CardPreview extends StatelessWidget {
  const _CardPreview({
    required this.title,
    required this.price,
    required this.category,
  });

  final String title;
  final int price;
  final RewardCategory category;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 260,
      child: RewardCard(
        showBuyAction: false,
        reward: Reward(
          id: 'preview',
          title: title,
          category: category,
          priceCoins: price,
        ),
      ),
    );
  }
}
