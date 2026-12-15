import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'task.freezed.dart';

enum TaskCategory { study, work, sport, other }

enum RecurrenceType { none, daily, weekly, monthly }

/// Экземпляр повторяющейся задачи на конкретную дату.
class TodayTask {
  const TodayTask({required this.task, required this.isDone});

  final Task task;
  final bool isDone;
}

@freezed
abstract class Task with _$Task {
  const Task._();

  const factory Task({
    required String id,
    required String title,
    String? description,
    TaskCategory? category,
    required int rewardCoins,
    required DateTime startDate,
    RecurrenceType? recurrenceType,
    @Default([]) List<int> recurrenceDays,
    DateTime? recurrenceEndDate,
    @Default(true) bool isActive,
  }) = _Task;

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      category: TaskCategory.values.firstWhereOrNull(
        (value) => value.name == json['category'],
      ),
      rewardCoins: (json['reward_coins'] as num).toInt(),
      startDate: DateTime.parse(json['start_date'] as String),
      recurrenceType: RecurrenceType.values.firstWhereOrNull(
        (value) => value.name == json['recurrence_type'],
      ),
      recurrenceDays:
          (json['recurrence_days'] as List<dynamic>?)
              ?.map((value) => (value as num).toInt())
              .toList() ??
          const [],
      recurrenceEndDate: json['recurrence_end_date'] == null
          ? null
          : DateTime.parse(json['recurrence_end_date'] as String),
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  TaskCategory get categoryOrDefault => category ?? TaskCategory.other;

  RecurrenceType get recurrenceTypeOrDefault =>
      recurrenceType ?? RecurrenceType.none;

  /// Разворачивает расписание повторов на конкретную дату (правила п. 5.3 PRD).
  bool occursOn(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    if (day.isBefore(start)) {
      return false;
    }
    final end = recurrenceEndDate;
    if (end != null) {
      final endDate = DateTime(end.year, end.month, end.day);
      if (day.isAfter(endDate)) {
        return false;
      }
    }

    return switch (recurrenceTypeOrDefault) {
      RecurrenceType.none => day == start,
      RecurrenceType.daily => true,
      RecurrenceType.weekly => recurrenceDays.contains(day.weekday),
      RecurrenceType.monthly => day.day == start.day,
    };
  }
}

/// Данные формы повторения (UI), не хранится в БД напрямую.
class RecurrenceData {
  const RecurrenceData({
    this.type = RecurrenceType.none,
    this.weekdays = const {},
    this.endDate,
  });

  final RecurrenceType type;
  final Set<int> weekdays;
  final DateTime? endDate;
}

extension RecurrenceTypeLabel on RecurrenceType {
  String get label => switch (this) {
    RecurrenceType.none => 'Не повторять',
    RecurrenceType.daily => 'Каждый день',
    RecurrenceType.weekly => 'Каждую неделю',
    RecurrenceType.monthly => 'Каждый месяц',
  };
}

extension TaskCategoryView on TaskCategory {
  String get label => switch (this) {
    TaskCategory.study => 'Учёба',
    TaskCategory.work => 'Работа',
    TaskCategory.sport => 'Спорт',
    TaskCategory.other => 'Другое',
  };
}
