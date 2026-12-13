import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/task_fixture.dart';

part 'today_tasks_controller.g.dart';

@riverpod
class TodayTasks extends _$TodayTasks {
  @override
  List<TaskFixture> build() {
    return const [
      TaskFixture(title: 'Сделать лабу по ИС', rewardCoins: 50, isDone: true),
      TaskFixture(title: 'Сходить в зал', rewardCoins: 100, isDone: true),
      TaskFixture(title: 'Прочитать статью по ML', rewardCoins: 30),
      TaskFixture(title: 'Выпить воды', rewardCoins: 10),
      TaskFixture(title: 'Порисовать', rewardCoins: 20),
    ];
  }

  void toggle(int index) {
    state = List.of(state)
      ..[index] = state[index].copyWith(isDone: !state[index].isDone);
  }
}
