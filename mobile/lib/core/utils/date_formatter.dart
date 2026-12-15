const _monthsShort = [
  'янв.',
  'февр.',
  'мар.',
  'апр.',
  'мая',
  'июн.',
  'июл.',
  'авг.',
  'сент.',
  'окт.',
  'нояб.',
  'дек.',
];

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// ISO date string (YYYY-MM-DD) in local time, the format expected by the
/// Supabase RPC occurrence_date parameters.
String toIsoDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String formatDateVerbose(DateTime date) {
  final now = DateTime.now();
  if (isSameDay(date, now)) {
    return 'Сегодня';
  }
  if (isSameDay(date, now.add(const Duration(days: 1)))) {
    return 'Завтра';
  }
  final base = '${date.day} ${_monthsShort[date.month - 1]}';
  return date.year == now.year ? base : '$base ${date.year}';
}

String formatDateWithTime(DateTime date) {
  final hh = date.hour.toString().padLeft(2, '0');
  final mm = date.minute.toString().padLeft(2, '0');
  return '${formatDateVerbose(date)}, $hh:$mm';
}
