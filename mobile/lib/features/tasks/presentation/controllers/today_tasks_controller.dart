import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/utils/app_messenger.dart';
import '../../../stats/presentation/controllers/stats_controller.dart';
import '../../../wallet/presentation/controllers/wallet_controller.dart';
import '../../data/tasks_repository.dart';
import '../../domain/task.dart';

part 'today_tasks_controller.g.dart';

/// Задачи, развёрнутые на сегодня, с признаком выполнения.
@riverpod
class TodayTasks extends _$TodayTasks {
  @override
  Future<List<TodayTask>> build() async {
    final repository = ref.watch(tasksRepositoryProvider);
    final today = DateTime.now();

    final tasks = await repository.fetchActive();
    final doneIds = await repository.fetchCompletedTaskIds(today);

    final occurrences = tasks
        .where((task) => task.occursOn(today))
        .map((task) => TodayTask(task: task, isDone: doneIds.contains(task.id)))
        .toList();

    occurrences.sort(_TaskOrdering.compare);
    return occurrences;
  }

  /// Выполнение/отмена через серверные RPC с идемпотентностью.
  Future<void> toggle(int index) async {
    final stateValue = state.value;
    if (stateValue == null || index >= stateValue.length) {
      return;
    }
    final entry = stateValue[index];
    final date = DateTime.now();

    try {
      if (entry.isDone) {
        await ref.read(tasksRepositoryProvider).undo(entry.task.id, date);
      } else {
        await ref.read(tasksRepositoryProvider).complete(entry.task.id, date);
      }
      ref.invalidateSelf();
      ref.invalidate(walletProvider);
      ref.invalidate(streakProvider);
      ref.invalidate(statsProvider);
      ref.invalidate(operationsProvider);
    } catch (error) {
      final text = error.toString().toLowerCase();
      if (text.contains('insufficient')) {
        showAppSnackBar(
          'Нельзя отменить: монеты уже потрачены или обменяны',
          error: true,
        );
      } else {
        showAppSnackBar(
          'Не удалось выполнить — проверь соединение',
          error: true,
        );
      }
      ref.invalidateSelf();
    }
  }
}

class _TaskOrdering {
  static int compare(TodayTask a, TodayTask b) {
    if (a.isDone != b.isDone) {
      return a.isDone ? 1 : -1;
    }
    return a.task.title.compareTo(b.task.title);
  }
}
