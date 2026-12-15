import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/wallet_repository.dart';
import '../../domain/operation.dart';
import '../../domain/wallet.dart';

part 'wallet_controller.g.dart';

@riverpod
Future<WalletInfo> wallet(Ref ref) {
  return ref.watch(walletRepositoryProvider).fetchWallet();
}

@riverpod
Future<List<Operation>> operations(Ref ref, {int limit = 100}) async {
  final operations = await ref
      .watch(walletRepositoryProvider)
      .fetchOperations(limit: limit);
  return operations;
}
