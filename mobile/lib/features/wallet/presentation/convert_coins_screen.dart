import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import '../../settings/presentation/controllers/profile_controller.dart';
import '../data/wallet_repository.dart';
import 'controllers/wallet_controller.dart';

class ConvertCoinsScreen extends ConsumerStatefulWidget {
  const ConvertCoinsScreen({super.key});

  @override
  ConsumerState<ConvertCoinsScreen> createState() => _ConvertCoinsScreenState();
}

class _ConvertCoinsScreenState extends ConsumerState<ConvertCoinsScreen> {
  int _coins = 0;
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    if (_loading || _coins <= 0) {
      return;
    }
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      await ref.read(walletRepositoryProvider).convert(coinsAmount: _coins);
      ref.invalidate(walletProvider);
      ref.invalidate(operationsProvider);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.successDeep,
          content: Text(
            'Обменяно ${formatCoins(_coins)} монет!',
            style: AppTypography.fieldValue,
          ),
        ),
      );
      context.pop();
    } catch (error) {
      String message = 'Конвертация не прошла — проверь соединение';
      if (error.toString().toLowerCase().contains('insufficient')) {
        message = 'Не хватает монет';
      }
      setState(() {
        _error = message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final wallet = ref.watch(walletProvider);
    final rate = ref.watch(coinsPerRubleProvider);
    final rateValue = rate.asData?.value ?? 10;
    final coinsBalance = wallet.asData?.value.coinsBalance ?? 0;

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
                  '${formatCoins(coinsBalance)} монет',
                  style: AppTypography.screenTitle.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 2),
                const Text(
                  'доступно для конвертации',
                  style: AppTypography.caption,
                ),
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
                            '\u2248 ${_coins ~/ rateValue} \u20BD',
                            style: AppTypography.screenTitle.copyWith(
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '$rateValue монет = 1 \u20BD',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Останется ${formatCoins((coinsBalance - _coins).clamp(0, coinsBalance))} монет',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              _error!,
              style: AppTypography.caption.copyWith(color: AppColors.error),
            ),
          ],
          const Spacer(),
          PrimaryButton(
            label: _loading ? 'Обмениваем…' : 'Конвертировать',
            onPressed: _coins > 0 && !_loading ? _submit : null,
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
