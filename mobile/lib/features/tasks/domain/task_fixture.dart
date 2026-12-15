import 'package:material_ui/material_ui.dart';

enum TaskCategory {
  study('Учёба', Icons.school_rounded),
  work('Работа', Icons.work_rounded),
  sport('Спорт', Icons.fitness_center_rounded),
  other('Другое', Icons.more_horiz_rounded);

  const TaskCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

class TaskFixture {
  const TaskFixture({
    required this.id,
    required this.title,
    required this.category,
    required this.rewardCoins,
    required this.date,
    this.isDone = false,
    this.description,
  });

  final String id;
  final String title;
  final TaskCategory category;
  final int rewardCoins;
  final DateTime date;
  final bool isDone;
  final String? description;

  TaskFixture copyWith({bool? isDone, DateTime? date}) {
    return TaskFixture(
      id: id,
      title: title,
      category: category,
      rewardCoins: rewardCoins,
      date: date ?? this.date,
      isDone: isDone ?? this.isDone,
      description: description,
    );
  }
}
