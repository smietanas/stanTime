import 'dart:convert';

import '../utils/time_utils.dart';
import 'day_entry.dart';

class AppState {
  final Map<String, DayEntry> entries;

  AppState({Map<String, DayEntry>? entries})
      : entries = Map<String, DayEntry>.unmodifiable(entries ?? <String, DayEntry>{});

  factory AppState.fromJson(Map<String, dynamic> json) {
    final rawEntries = json['entries'];
    final result = <String, DayEntry>{};
    if (rawEntries is Map<String, dynamic>) {
      for (final MapEntry(:key, :value) in rawEntries.entries) {
        if (value is Map<String, dynamic>) {
          final entry = DayEntry.fromJson(value);
          result[key] = entry..date = entry.date.isEmpty ? key : entry.date;
        }
      }
    }
    return AppState(entries: result);
  }

  factory AppState.fromExportText(String text) {
    final decoded = jsonDecode(text);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Nieprawidłowy plik stanTime');
    }
    return AppState.fromJson(decoded);
  }

  Map<String, dynamic> toJson() => {
        'app': 'stanTime',
        'version': 1,
        'entries': entries.map(
          (key, value) => MapEntry<String, dynamic>(key, value.toJson()),
        ),
      };

  String toExportText() => const JsonEncoder.withIndent('  ').convert(toJson());

  DayEntry entryFor(DateTime date) =>
      entries[dateKey(date)] ?? DayEntry(date: dateKey(date));

  AppState withEntry(DayEntry entry) {
    final copy = Map<String, DayEntry>.from(entries);
    copy[entry.date] = entry;
    return AppState(entries: copy);
  }

  AppState withLeaveRange(DateTime from, DateTime to, bool isLeave) {
    final copy = Map<String, DayEntry>.from(entries);
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);
    var day = start;
    while (!day.isAfter(end)) {
      final key = dateKey(day);
      final existing = copy[key] ?? DayEntry(date: key);
      final updated = DayEntry.from(existing)..isLeave = isLeave;
      copy[key] = updated;
      day = day.add(const Duration(days: 1));
    }
    return AppState(entries: copy);
  }
}
