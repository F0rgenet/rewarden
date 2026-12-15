import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/task_fixture.dart';

part 'today_tasks_controller.g.dart';

@riverpod
class TodayTasks extends _$TodayTasks {
  @override
  List<TaskFixture> build() {
    final today = DateTime.now();

    TaskFixture task(
      String id,
      String title,
      TaskCategory category,
      int rewardCoins, {
      bool isDone = false,
    }) {
      return TaskFixture(
        id: id,
        title: title,
        category: category,
        rewardCoins: rewardCoins,
        date: today,
        isDone: isDone,
      );
    }

    return [
      task('lab', 'Сделать лабу по ИС', TaskCategory.study, 50, isDone: true),
      task('gym', 'Сходить в зал', TaskCategory.sport, 100, isDone: true),
      task('ml-article', 'Прочитать статью по ML', TaskCategory.study, 30),
      task('water', 'Выпить воды', TaskCategory.other, 10),
      task('drawing', 'Порисовать', TaskCategory.other, 20),
    ];
  }

  void toggle(int index) {
    state = List.of(state)
      ..[index] = state[index].copyWith(isDone: !state[index].isDone);
  }
}
