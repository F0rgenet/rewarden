import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rewarden/features/settings/data/profile_repository.dart';
import 'package:rewarden/features/settings/domain/profile.dart';
import 'package:rewarden/features/settings/presentation/settings_screen.dart';
import 'package:rewarden/features/shop/data/rewards_repository.dart';
import 'package:rewarden/features/shop/domain/reward.dart';
import 'package:rewarden/features/shop/presentation/shop_screen.dart';
import 'package:rewarden/features/wallet/data/wallet_repository.dart';
import 'package:rewarden/features/wallet/domain/operation.dart';
import 'package:rewarden/features/wallet/domain/wallet.dart';

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository(this.profile);

  final Profile profile;

  @override
  Future<Profile> fetch() async => profile;

  @override
  Future<void> update({
    String? displayName,
    String? timezone,
    bool? notificationsEnabled,
  }) async {}

  @override
  Future<int> fetchCoinsPerRuble() => Future.value(10);
}

class FakeWalletRepository implements WalletRepository {
  @override
  Future<WalletInfo> fetchWallet() => Future.value(
    const WalletInfo(
      coinsBalance: 2450,
      moneyBalance: 820,
      totalConverted: 2000,
      totalExpenses: 1180,
    ),
  );

  @override
  Future<List<Operation>> fetchOperations({int limit = 100}) =>
      Future.value([]);

  @override
  Future<void> convert({required int coinsAmount}) async {}

  @override
  Future<void> convertRubles({required double rubAmount}) async {}

  @override
  Future<void> cancelExpense({required String transactionId}) async {}

  @override
  Future<void> addExpense({
    required String title,
    required double amount,
  }) async {}
}

class FakeRewardsRepository implements RewardsRepository {
  FakeRewardsRepository(this.rewards);

  final List<Reward> rewards;

  @override
  Future<List<Reward>> fetchActive() => Future.value(rewards);

  @override
  Future<Reward> create({
    required String title,
    String? description,
    required RewardCategory category,
    required int priceCoins,
  }) => throw UnimplementedError();

  @override
  Future<void> archive(String id) async {}

  @override
  Future<int> purchase(String rewardId) => throw UnimplementedError();

  @override
  Future<String?> signedUrl(Reward reward) => Future.value(null);

  @override
  Future<void> delete(String id, {String? imagePath}) async {}
}

Widget _scope({required Widget child, required List<Reward> rewards}) {
  final fakeProfile = FakeProfileRepository(
    const Profile(id: 'u1', displayName: 'Павел', timezone: 'Europe/Moscow'),
  );

  return ProviderScope(
    overrides: [
      profileRepositoryProvider.overrideWithValue(fakeProfile),
      walletRepositoryProvider.overrideWithValue(FakeWalletRepository()),
      rewardsRepositoryProvider.overrideWithValue(
        FakeRewardsRepository(rewards),
      ),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  testWidgets('settings profile card opens name edit sheet', (tester) async {
    await tester.pumpWidget(
      _scope(child: const SettingsScreen(), rewards: const []),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Павел'));
    await tester.pumpAndSettle();

    expect(find.text('Имя пользователя'), findsOneWidget);
    expect(find.text('Сохранить'), findsOneWidget);
  });

  testWidgets('shop shows empty state when no rewards match filter', (
    tester,
  ) async {
    await tester.pumpWidget(
      _scope(child: const ShopScreen(), rewards: const []),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Другое'));
    await tester.pumpAndSettle();

    expect(find.text('Пока у тебя нет\nнаград в магазине'), findsOneWidget);
    expect(find.text('Вернуться на главную'), findsOneWidget);
  });

  testWidgets('shop renders rewards from repository', (tester) async {
    await tester.pumpWidget(
      _scope(
        child: const ShopScreen(),
        rewards: const [
          Reward(
            id: 'r1',
            title: 'Red Bull',
            category: RewardCategory.drinks,
            priceCoins: 300,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Red Bull'), findsOneWidget);
    expect(find.text('Купить'), findsOneWidget);
  });
}
