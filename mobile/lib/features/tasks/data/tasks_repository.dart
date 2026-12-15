import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/network/supabase_client.dart';
import '../../../core/utils/date_formatter.dart';
import '../domain/task.dart';

part 'tasks_repository.g.dart';

@riverpod
TasksRepository tasksRepository(Ref ref) {
  return TasksRepository(ref.watch(supabaseClientProvider));
}

class TasksRepository {
  const TasksRepository(this._client);

  final SupabaseClient _client;

  SupabaseQueryBuilder get _tasks => _client.from('tasks');

  Future<List<Task>> fetchActive() async {
    final rows = await _tasks
        .select()
        .eq('is_active', true)
        .order('created_at', ascending: true);
    return rows.map(Task.fromJson).toList();
  }

  Future<Set<String>> fetchCompletedTaskIds(DateTime date) async {
    final rows = await _client
        .from('task_completions')
        .select('task_id')
        .eq('occurrence_date', toIsoDate(date));
    return rows.map<String>((row) => row['task_id'] as String).toSet();
  }

  Future<Task> create({
    required String title,
    String? description,
    required TaskCategory category,
    required int rewardCoins,
    required DateTime startDate,
    required RecurrenceType recurrenceType,
    List<int> recurrenceDays = const [],
    DateTime? recurrenceEndDate,
  }) async {
    final row = await _tasks
        .insert({
          'user_id': _client.auth.currentUser!.id,
          'title': title,
          if (description != null && description.isNotEmpty)
            'description': description,
          'category': category.name,
          'reward_coins': rewardCoins,
          'start_date': toIsoDate(startDate),
          'recurrence_type': recurrenceType.name,
          if (recurrenceDays.isNotEmpty) 'recurrence_days': recurrenceDays,
          if (recurrenceEndDate != null)
            'recurrence_end_date': toIsoDate(recurrenceEndDate),
        })
        .select()
        .single();
    return Task.fromJson(row);
  }

  Future<Task> update(Task task) async {
    final row = await _tasks
        .update({
          'title': task.title,
          'description': task.description,
          'category': task.categoryOrDefault.name,
          'reward_coins': task.rewardCoins,
          'start_date': toIsoDate(task.startDate),
          'recurrence_type': task.recurrenceTypeOrDefault.name,
          'recurrence_days': task.recurrenceDays,
          'recurrence_end_date': task.recurrenceEndDate == null
              ? null
              : toIsoDate(task.recurrenceEndDate!),
        })
        .eq('id', task.id)
        .select()
        .single();
    return Task.fromJson(row);
  }

  /// Архивирование вместо удаления: история выполнений должна сохраняться
  /// (п. 5.5 PRD), а FK-каскад удалил бы task_completions.
  Future<void> archive(String id) async {
    await _tasks.update({'is_active': false}).eq('id', id);
  }

  /// Возвращает новый баланс монет.
  Future<int> complete(String taskId, DateTime date) async {
    final result = await _client.rpc(
      'complete_task',
      params: {
        'p_task_id': taskId,
        'p_occurrence_date': toIsoDate(date),
        'p_idempotency_key': const Uuid().v4(),
      },
    ) as Map<String, dynamic>;
    return (result['coins_balance'] as num).toInt();
  }

  /// Возвращает новый баланс монет.
  Future<int> undo(String taskId, DateTime date) async {
    final result = await _client.rpc(
      'undo_task_completion',
      params: {
        'p_task_id': taskId,
        'p_occurrence_date': toIsoDate(date),
        'p_idempotency_key': const Uuid().v4(),
      },
    ) as Map<String, dynamic>;
    return (result['coins_balance'] as num).toInt();
  }
}
