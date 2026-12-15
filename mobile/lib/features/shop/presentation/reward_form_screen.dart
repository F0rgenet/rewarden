import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/supabase_client.dart';
import '../../../core/utils/app_messenger.dart';
import 'widgets/reward_card.dart' show RewardCategoryView;
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/coin_icon.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_scaffold.dart';
import 'controllers/rewards_controller.dart';
import '../data/rewards_repository.dart';
import '../domain/reward.dart';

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
      if (!mounted) {
        return;
      }
      ref.invalidate(rewardsProvider);
      setState(() {
        _created = created;
        _saving = false;
      });
      // Карточка создана — сразу запускаем генерацию картинки:
      // превью внизу формы показывает загрузку и обновляется само.
      await _generate();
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
      if (!mounted) {
        return;
      }
      ref.invalidate(rewardsProvider);
      setState(() {
        _created = updated;
        _imageUrl = url;
        _generating = false;
      });
    } catch (error) {
      final text = error.toString();
      showAppSnackBar(
        text.contains('balance')
            ? 'На Polza.ai закончился баланс — пополни его на polza.ai'
            : 'Не получилось сгенерировать — попробуй ещё раз',
        error: true,
      );
      if (mounted) {
        setState(() => _generating = false);
      }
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
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            // Превью карточки: после создания показывает загрузку генерации,
            // затем — готовую картинку на градиентном фоне
            _CardPreview(
              title: _titleController.text.trim().isEmpty
                  ? 'Название'
                  : _titleController.text.trim(),
              price: _price,
              category: _category,
              imageUrl: _imageUrl,
              isLoading: _created != null && _generating,
            ),
            if (_generateError != null) ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _generateError!,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                  GestureDetector(
                    onTap: _generate,
                    child: const Text('Повторить', style: AppTypography.link),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            if (_created == null)
              PrimaryButton(
                label: _saving ? 'Сохраняем…' : 'Добавить награду',
                onPressed: _save,
              )
            else
              PrimaryButton(label: 'Готово', onPressed: _done),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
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
    required this.imageUrl,
    required this.isLoading,
  });

  final String title;
  final int price;
  final RewardCategory category;
  final String? imageUrl;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null;

    return SizedBox(
      height: 260,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // До готовности картинки — фон категории (градиент),
          // после — градиентная текстура с наложенным предметом
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: hasImage
                ? Image.asset(
                    'assets/images/reward_card_bg.png',
                    fit: BoxFit.cover,
                    opacity: const AlwaysStoppedAnimation(0.9),
                  )
                : DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          category.accent.withValues(alpha: 0.35),
                          category.accentDeep,
                        ],
                      ),
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: isLoading
                  ? const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: AppColors.gold),
                        SizedBox(height: AppSpacing.md),
                        Text(
                          'Рисуем награду…\nОбычно это занимает до минуты',
                          style: AppTypography.caption,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    )
                  : hasImage
                  ? Image.network(
                      imageUrl!,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.medium,
                    )
                  : Icon(category.icon, size: 56, color: category.accent),
            ),
          ),
          Positioned(
            left: AppSpacing.md,
            bottom: AppSpacing.sm,
            child: Text(
              title,
              style: AppTypography.cardTitle.copyWith(fontSize: 15),
            ),
          ),
          Positioned(
            left: AppSpacing.md,
            bottom: AppSpacing.sm + 20,
            child: Row(
              children: [
                const CoinIcon(size: 14),
                const SizedBox(width: 4),
                Text(
                  '$price',
                  style: AppTypography.cardValue.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
