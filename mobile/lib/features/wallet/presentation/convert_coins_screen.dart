import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/coin_formatter.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/coin_icon.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_scaffold.dart';
import '../../../core/constants/app_config.dart';
import '../domain/operation_fixture.dart';

class ConvertCoinsScreen extends StatefulWidget {
  const ConvertCoinsScreen({super.key});

  @override
  State<ConvertCoinsScreen> createState() => _ConvertCoinsScreenState();
}

class _ConvertCoinsScreenState extends State<ConvertCoinsScreen> {
  int _coins = 0;

  @override
  Widget build(BuildContext context) {
    return ScreenScaffold(
      title: 'Конвертация',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              children: [
                const CoinIcon(size: 40),
                const SizedBox(height: AppSpacing.md),
                Text(
                  '${formatCoins(stubCoinsBalance)} монет',
                  style: AppTypography.screenTitle.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 2),
                Text('доступно для конвертации', style: AppTypography.caption),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppTextField(
            label: 'Сколько монет обменять',
            hint: '0',
            keyboardType: TextInputType.number,
            onChanged: (value) =>
                setState(() => _coins = int.tryParse(value) ?? 0),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ты получишь',
                            style: AppTypography.fieldLabel,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '\u2248 ${_coins ~/ kCoinsPerRuble} \u20BD',
                            style: AppTypography.screenTitle.copyWith(
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '$kCoinsPerRuble монет = 1 \u20BD',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Останется ${formatCoins(stubCoinsBalance - _coins)} монет',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          const Spacer(),
          PrimaryButton(
            label: 'Конвертировать',
            onPressed: _coins > 0 ? () => context.pop() : null,
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
