import 'package:freezed_annotation/freezed_annotation.dart';

part 'wallet.freezed.dart';

@freezed
abstract class WalletInfo with _$WalletInfo {
  const WalletInfo._();

  const factory WalletInfo({
    required int coinsBalance,
    required double moneyBalance,
    required double totalConverted,
    required double totalExpenses,
  }) = _WalletInfo;

  factory WalletInfo.fromJson(Map<String, dynamic> json) {
    return WalletInfo(
      coinsBalance: (json['coins_balance'] as num).toInt(),
      moneyBalance: (json['money_balance'] as num).toDouble(),
      totalConverted: (json['total_converted'] as num).toDouble(),
      totalExpenses: (json['total_expenses'] as num).toDouble(),
    );
  }
}
