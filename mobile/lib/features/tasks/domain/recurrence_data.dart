enum RecurrenceType { none, daily, weekly, monthly }

extension RecurrenceTypeLabel on RecurrenceType {
  String get label => switch (this) {
    RecurrenceType.none => 'Не повторять',
    RecurrenceType.daily => 'Каждый день',
    RecurrenceType.weekly => 'Каждую неделю',
    RecurrenceType.monthly => 'Каждый месяц',
  };
}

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
