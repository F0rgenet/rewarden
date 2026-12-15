import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_scaffold.dart';

class AddExpenseScreen extends StatelessWidget {
  const AddExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenScaffold(
      title: 'Добавить расход',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.asset(
                'assets/images/illustrations/wallet_expense.png',
                width: 240,
                height: 240,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            const AppTextField(label: 'Название', hint: 'Кофе'),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              label: 'Сумма',
              hint: '180',
              keyboardType: TextInputType.number,
              suffix: const Padding(
                padding: EdgeInsets.only(right: AppSpacing.lg),
                child: Text('\u20BD', style: AppTypography.fieldValue),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            PrimaryButton(label: 'Сохранить', onPressed: () => context.pop()),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }
}
