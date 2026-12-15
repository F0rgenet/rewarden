import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/network/supabase_client.dart';
import '../domain/reward.dart';

part 'rewards_repository.g.dart';

@riverpod
RewardsRepository rewardsRepository(Ref ref) {
  return RewardsRepository(ref.watch(supabaseClientProvider));
}

class RewardsRepository {
  const RewardsRepository(this._client);

  final SupabaseClient _client;

  SupabaseQueryBuilder get _rewards => _client.from('rewards');

  Future<List<Reward>> fetchActive() async {
    final rows = await _rewards
        .select()
        .eq('is_archived', false)
        .order('created_at', ascending: true);
    final rewards = rows.map(Reward.fromJson).toList();
    for (var i = 0; i < rewards.length; i++) {
      rewards[i] = rewards[i].copyWith(imageUrl: await signedUrl(rewards[i]));
    }
    return rewards;
  }

  /// Бакет приватный — отдаём временный подписанный URL на час.
  Future<String?> signedUrl(Reward reward) async {
    final path = reward.imagePath;
    if (path == null || path.isEmpty) {
      return null;
    }
    try {
      return await _client.storage
          .from('reward-images')
          .createSignedUrl(path, 3600);
    } catch (_) {
      return null;
    }
  }

  Future<Reward> create({
    required String title,
    String? description,
    required RewardCategory category,
    required int priceCoins,
  }) async {
    final row = await _rewards
        .insert({
          'user_id': _client.auth.currentUser!.id,
          'title': title,
          if (description != null && description.isNotEmpty)
            'description': description,
          'category': category.name,
          'price_coins': priceCoins,
        })
        .select()
        .single();
    return Reward.fromJson(row);
  }

  /// «Удаление» награды: архивируем строку — история покупок сохраняется,
  /// картинка из Storage убирается (best effort, бакет пользователя).
  Future<void> delete(String id, {String? imagePath}) async {
    await _rewards.update({'is_archived': true}).eq('id', id);
    if (imagePath != null && imagePath.isNotEmpty) {
      try {
        await _client.storage.from('reward-images').remove([imagePath]);
      } catch (_) {
        // осиротевший файл не мешает — политика Storage разрешает юзеру
        // удалить его позже, а карточка уже скрыта из магазина
      }
    }
  }

  /// Возвращает новый баланс монет; кидает при нехватке средств.
  /// Архивирование вместо жёсткого удаления: история покупок сохраняется.
  Future<void> archive(String id) async {
    await _rewards.update({'is_archived': true}).eq('id', id);
  }

  Future<int> purchase(String rewardId) async {
    final result = await _client.rpc(
      'purchase_reward',
      params: {'p_reward_id': rewardId, 'p_idempotency_key': const Uuid().v4()},
    ) as Map<String, dynamic>;
    return (result['coins_balance'] as num).toInt();
  }
}
