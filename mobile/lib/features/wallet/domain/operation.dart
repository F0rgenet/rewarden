import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'operation.freezed.dart';

enum OperationType {
  taskReward('task_reward'),
  taskRewardReversal('task_reward_reversal'),
  rewardPurchase('reward_purchase'),
  conversion('conversion'),
  expense('expense'),
  expenseRefund('expense_refund');

  const OperationType(this.dbName);

  final String dbName;

  static OperationType parse(String? value) =>
      OperationType.values.firstWhereOrNull((item) => item.dbName == value) ??
      OperationType.expense;
}

enum OperationCurrency {
  coins('coins'),
  rub('rub');

  const OperationCurrency(this.dbName);

  final String dbName;

  static OperationCurrency parse(String? value) =>
      OperationCurrency.values.firstWhereOrNull(
        (item) => item.dbName == value,
      ) ??
      OperationCurrency.rub;
}

@freezed
abstract class Operation with _$Operation {
  const Operation._();

  const factory Operation({
    required String id,
    required OperationType type,
    required OperationCurrency currency,
    required double amount,
    required String description,
    required DateTime createdAt,
  }) = _Operation;

  factory Operation.fromJson(Map<String, dynamic> json) {
    return Operation(
      id: json['id'] as String,
      type: OperationType.parse(json['type'] as String?),
      currency: OperationCurrency.parse(json['currency'] as String?),
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  bool get isPositive => amount >= 0;
}
