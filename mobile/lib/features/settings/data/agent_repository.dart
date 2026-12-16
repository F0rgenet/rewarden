import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/supabase_client.dart';

part 'agent_repository.g.dart';

class AgentToken {
  const AgentToken({
    required this.id,
    required this.name,
    required this.createdAt,
    this.lastUsedAt,
  });

  factory AgentToken.fromJson(Map<String, dynamic> json) {
    return AgentToken(
      id: json['id'] as String,
      name: json['name'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      lastUsedAt: json['last_used_at'] == null
          ? null
          : DateTime.parse(json['last_used_at'] as String),
    );
  }

  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime? lastUsedAt;
}

class CreatedAgentKey {
  const CreatedAgentKey({required this.token, required this.rawKey});

  final AgentToken token;
  final String rawKey;
}

@riverpod
AgentRepository agentRepository(Ref ref) {
  return AgentRepository(ref.watch(supabaseClientProvider));
}

@riverpod
Future<List<AgentToken>> agentTokens(Ref ref) {
  return ref.watch(agentRepositoryProvider).fetchTokens();
}

class AgentRepository {
  const AgentRepository(this._client);

  final SupabaseClient _client;

  Future<List<AgentToken>> fetchTokens() async {
    final rows = await _client
        .from('agent_tokens')
        .select()
        .eq('revoked', false)
        .order('created_at', ascending: false);
    return rows.map(AgentToken.fromJson).toList();
  }

  /// Возвращает сырой ключ ровно один раз — в БД хранится только SHA-256 хеш.
  Future<CreatedAgentKey> create({required String name}) async {
    final random = Random.secure();
    final hex = List.generate(
      24,
      (_) => random.nextInt(256),
    ).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    final rawKey = 'rwagd_$hex';
    final keyHash = sha256.convert(utf8.encode(rawKey)).toString();

    final row = await _client
        .from('agent_tokens')
        .insert({
          'user_id': _client.auth.currentUser!.id,
          'name': name,
          'key_hash': keyHash,
        })
        .select('id, name, created_at')
        .single();
    return CreatedAgentKey(
      token: AgentToken(
        id: row['id'] as String,
        name: row['name'] as String,
        createdAt: DateTime.parse(row['created_at'] as String),
      ),
      rawKey: rawKey,
    );
  }

  Future<void> revoke(String id) async {
    await _client
        .from('agent_tokens')
        .update({'revoked': true})
        .eq('id', id)
        .eq('user_id', _client.auth.currentUser!.id);
  }
}
