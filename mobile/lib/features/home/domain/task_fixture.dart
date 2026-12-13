class TaskFixture {
  const TaskFixture({
    required this.title,
    required this.rewardCoins,
    this.isDone = false,
  });

  final String title;
  final int rewardCoins;
  final bool isDone;

  TaskFixture copyWith({bool? isDone}) {
    return TaskFixture(
      title: title,
      rewardCoins: rewardCoins,
      isDone: isDone ?? this.isDone,
    );
  }
}
