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

enum ConvertDirection { coinsToRub, rubToCoins }

class ConvertCoinsScreen extends ConsumerStatefulWidget {
  const ConvertCoinsScreen({super.key});

  @override
  ConsumerState<ConvertCoinsScreen> createState() => _ConvertCoinsScreenState();
}

class _ConvertCoinsScreenState extends ConsumerState<ConvertCoinsScreen> {
  ConvertDirection _direction = ConvertDirection.coinsToRub;
  int _coins = 0;
  double _rub = 0;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) {
      return;
    }
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      final repository = ref.read(walletRepositoryProvider);
      if (_direction == ConvertDirection.coinsToRub) {
        await repository.convert(coinsAmount: _coins);
      } else {
        await repository.convertRubles(rubAmount: _rub);
      }
      ref.invalidate(walletProvider);
      ref.invalidate(operationsProvider);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.successDeep,
          content: Text(
            _direction == ConvertDirection.coinsToRub
                ? 'Обменяно ${formatCoins(_coins)} монет!'
                : 'Обменяно ${_rub.toStringAsFixed(0)} \u20BD!',
            style: AppTypography.fieldValue,
          ),
        ),
      );
      context.pop();
    } catch (error) {
      String message = 'Конвертация не прошла — проверь соединение';
      final text = error.toString().toLowerCase();
      if (text.contains('insufficient coins')) {
        message = 'Не хватает монет';
      } else if (text.contains('insufficient money')) {
        message = 'Не хватает рублей — отрицательный баланс обмену не подлежит';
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
    final moneyBalance = wallet.asData?.value.moneyBalance ?? 0;
    final isCoinsToRub = _direction == ConvertDirection.coinsToRub;

    return ScreenScaffold(
      title: 'Конвертация',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DirectionToggle(
            selected: _direction,
            onSelect: (direction) => setState(() {
              _direction = direction;
              _error = null;
            }),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              children: [
                isCoinsToRub
                    ? const CoinIcon(size: 40)
                    : const Icon(
                        Icons.currency_ruble_rounded,
                        size: 40,
                        color: AppColors.success,
                      ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  isCoinsToRub
                      ? '${formatCoins(coinsBalance)} монет'
                      : '${moneyBalance.toStringAsFixed(0)} \u20BD',
                  style: AppTypography.screenTitle.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 2),
                Text(
                  isCoinsToRub
                      ? 'доступно для конвертации'
                      : 'доступно для обмена (минус не конвертируется)',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppTextField(
            label: isCoinsToRub
                ? 'Сколько монет обменять'
                : 'Сколько рублей обменять',
            hint: '0',
            keyboardType: TextInputType.number,
            onChanged: (value) => setState(() {
              if (isCoinsToRub) {
                _coins = int.tryParse(value) ?? 0;
              } else {
                _rub = double.tryParse(value.replaceAll(',', '.')) ?? 0;
              }
            }),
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
                const Text('Ты получишь', style: AppTypography.fieldLabel),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isCoinsToRub
                      ? '\u2248 ${_coins ~/ rateValue} \u20BD'
                      : '\u2248 ${(_rub * rateValue).toStringAsFixed(0)} монет',
                  style: AppTypography.screenTitle.copyWith(
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  isCoinsToRub
                      ? 'Останется ${formatCoins((coinsBalance - _coins).clamp(0, coinsBalance))} монет'
                      : 'Останется ${(moneyBalance - _rub).toStringAsFixed(2)} \u20BD',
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
            label: _loading
                ? 'Обмениваем…'
                : isCoinsToRub
                ? 'Конвертировать'
                : 'Обменять на монеты',
            onPressed: !_loading && (isCoinsToRub ? _coins > 0 : _rub > 0)
                ? _submit
                : null,
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _DirectionToggle extends StatelessWidget {
  const _DirectionToggle({required this.selected, required this.onSelect});

  final ConvertDirection selected;
  final ValueChanged<ConvertDirection> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        children: [
          for (final direction in ConvertDirection.values)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelect(direction),
                child: Container(
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: direction == selected
                        ? (direction == ConvertDirection.coinsToRub
                              ? AppColors.purpleGradient
                              : AppColors.primaryGradient)
                        : null,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    direction == ConvertDirection.coinsToRub
                        ? 'Монеты → \u20BD'
                        : '\u20BD → Монеты',
                    style: AppTypography.fieldValue.copyWith(
                      color: direction == selected
                          ? AppColors.onPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
