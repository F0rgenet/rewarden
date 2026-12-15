import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/illustration_placeholder.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_scaffold.dart';
import '../data/wallet_repository.dart';
import 'controllers/wallet_controller.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_loading) {
      return;
    }
    final title = _titleController.text.trim();
    final amount = double.tryParse(_amountController.text.replaceAll(',', '.'));
    if (title.isEmpty) {
      setState(() => _error = 'Введи название расхода');
      return;
    }
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Сумма должна быть больше нуля');
      return;
    }

    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      await ref
          .read(walletRepositoryProvider)
          .addExpense(title: title, amount: amount);
      ref.invalidate(walletProvider);
      ref.invalidate(operationsProvider);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.successDeep,
          content: Text(
            'Расход «$title» записан',
            style: AppTypography.fieldValue,
          ),
        ),
      );
      context.pop();
    } catch (error) {
      setState(() {
        _error = 'Не удалось сохранить — проверь соединение';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScreenScaffold(
      title: 'Добавить расход',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: IllustrationPlaceholder(art: PlaceholderArt.wallet),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              label: 'Название',
              hint: 'Кофе',
              controller: _titleController,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              label: 'Сумма',
              hint: '180',
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                _error!,
                style: AppTypography.caption.copyWith(color: AppColors.error),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: _loading ? 'Сохраняем…' : 'Сохранить',
              onPressed: _save,
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }
}
