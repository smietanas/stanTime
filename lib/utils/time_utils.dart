const List<String> kMonthNames = [
  'Styczeń',
  'Luty',
  'Marzec',
  'Kwiecień',
  'Maj',
  'Czerwiec',
  'Lipiec',
  'Sierpień',
  'Wrzesień',
  'Październik',
  'Listopad',
  'Grudzień',
];

const List<String> kWeekdayShort = ['Pon', 'Wt', 'Śr', 'Czw', 'Pt', 'Sob', 'Nie'];

String dateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

DateTime parseDateKey(String key) {
  final parts = key.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

DateTime mondayOf(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  return day.subtract(Duration(days: day.weekday - 1));
}

String weekdayShort(DateTime date) => kWeekdayShort[date.weekday - 1];

String formatDatePl(DateTime date) {
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  return '$d.$m.${date.year}';
}

String formatDateWithWeekday(DateTime date) =>
    '${weekdayShort(date)}, ${formatDatePl(date)}';

String formatTimeMinutes(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
}

String formatDuration(int minutes) {
  final sign = minutes < 0 ? '-' : '';
  final value = minutes.abs();
  final h = value ~/ 60;
  final m = value % 60;
  return '$sign$h h ${m.toString().padLeft(2, '0')} min';
}

int hoursToMinutes(double hours) => (hours * 60).round();

double minutesToHours(int minutes) => minutes / 60.0;

String hoursLabel(int minutes) => minutesToHours(minutes).toStringAsFixed(2);

int? parseHoursText(String text) {
  final normalized = text.trim().replaceAll(',', '.');
  if (normalized.isEmpty) return null;
  final value = double.tryParse(normalized);
  if (value == null || value < 0) return null;
  return hoursToMinutes(value);
}
