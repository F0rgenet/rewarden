import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

enum OperationCurrency { coins, rubles }

enum OperationType { taskReward, rewardPurchase, conversion, expense }

extension OperationTypeView on OperationType {
  IconData get icon => switch (this) {
    OperationType.taskReward => Icons.task_alt_rounded,
    OperationType.rewardPurchase => Icons.card_giftcard_rounded,
    OperationType.conversion => Icons.sync_rounded,
    OperationType.expense => Icons.shopping_cart_rounded,
  };

  Color get accent => switch (this) {
    OperationType.taskReward => AppColors.gold,
    OperationType.rewardPurchase => AppColors.secondary,
    OperationType.conversion => AppColors.success,
    OperationType.expense => AppColors.error,
  };
}

class OperationFixture {
  const OperationFixture({
    required this.title,
    required this.dateLabel,
    required this.type,
    required this.currency,
    required this.amount,
  });

  final String title;
  final String dateLabel;
  final OperationType type;
  final OperationCurrency currency;
  final int amount;

  bool get isPositive => amount >= 0;
}

const walletOperations = [
  OperationFixture(
    title: 'Кофе',
    dateLabel: 'Сегодня, 16:20',
    type: OperationType.expense,
    currency: OperationCurrency.rubles,
    amount: -180,
  ),
  OperationFixture(
    title: 'Конвертация',
    dateLabel: 'Сегодня, 14:12',
    type: OperationType.conversion,
    currency: OperationCurrency.rubles,
    amount: 100,
  ),
  OperationFixture(
    title: 'Red Bull',
    dateLabel: 'Вчера, 20:45',
    type: OperationType.rewardPurchase,
    currency: OperationCurrency.coins,
    amount: -300,
  ),
  OperationFixture(
    title: 'Продукты',
    dateLabel: 'Вчера, 18:30',
    type: OperationType.expense,
    currency: OperationCurrency.rubles,
    amount: -520,
  ),
];

const historyOperations = [
  OperationFixture(
    title: 'Лаба по ИС',
    dateLabel: 'Сегодня, 21:05',
    type: OperationType.taskReward,
    currency: OperationCurrency.coins,
    amount: 50,
  ),
  ...walletOperations,
  OperationFixture(
    title: 'Наушники',
    dateLabel: '12 дек., 19:40',
    type: OperationType.rewardPurchase,
    currency: OperationCurrency.coins,
    amount: -800,
  ),
  OperationFixture(
    title: 'Такси',
    dateLabel: '11 дек., 22:10',
    type: OperationType.expense,
    currency: OperationCurrency.rubles,
    amount: -340,
  ),
  OperationFixture(
    title: 'Конвертация',
    dateLabel: '10 дек., 13:00',
    type: OperationType.conversion,
    currency: OperationCurrency.rubles,
    amount: 500,
  ),
];

const stubCoinsBalance = 2450;
const stubMoneyBalance = 820;
const stubTotalConverted = 2000;
const stubTotalExpenses = 1180;

/// Display-only conversion rate; the server stores the authoritative value
/// in app_config (key = 'coins_per_ruble').
const kCoinsPerRuble = 10;
