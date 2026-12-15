import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/network/supabase_client.dart';
import '../domain/operation.dart';
import '../domain/wallet.dart';

part 'wallet_repository.g.dart';

@riverpod
WalletRepository walletRepository(Ref ref) {
  return WalletRepository(ref.watch(supabaseClientProvider));
}

class WalletRepository {
  const WalletRepository(this._client);

  final SupabaseClient _client;

  Future<WalletInfo> fetchWallet() async {
    final row = await _client.from('wallets').select().single();
    return WalletInfo.fromJson(row);
  }

  Future<List<Operation>> fetchOperations({int limit = 100}) async {
    final rows = await _client
        .from('transactions')
        .select()
        .order('created_at', ascending: false)
        .limit(limit);
    return rows.map(Operation.fromJson).toList();
  }

  Future<void> convert({required int coinsAmount}) async {
    await _client.rpc(
      'convert_coins',
      params: {
        'p_coins_amount': coinsAmount,
        'p_idempotency_key': const Uuid().v4(),
      },
    );
  }

  /// Возвращает деньги за расход обратно в баланс.
  Future<void> cancelExpense({required String transactionId}) async {
    await _client.rpc(
      'cancel_expense',
      params: {
        'p_transaction_id': transactionId,
        'p_idempotency_key': const Uuid().v4(),
      },
    );
  }

  /// Обратная конвертация: рубли -> монеты по серверному курсу.
  /// Отрицательный денежный баланс конвертации не подлежит.
  Future<void> convertRubles({required double rubAmount}) async {
    await _client.rpc(
      'convert_rubles',
      params: {
        'p_rub_amount': rubAmount,
        'p_idempotency_key': const Uuid().v4(),
      },
    );
  }

  Future<void> addExpense({
    required String title,
    required double amount,
  }) async {
    await _client.rpc(
      'add_expense',
      params: {
        'p_title': title,
        'p_amount': amount,
        'p_idempotency_key': const Uuid().v4(),
      },
    );
  }
}
