import 'package:flutter/material.dart';

import '../models/app_state.dart';
import '../utils/time_utils.dart';

class _DateRange {
  final DateTime start;
  final DateTime end;

  const _DateRange(this.start, this.end);

  int get days => end.difference(start).inDays + 1;
}

class DetailsScreen extends StatelessWidget {
  final AppState state;
  final VoidCallback onClose;

  const DetailsScreen({
    super.key,
    required this.state,
    required this.onClose,
  });

  List<_DateRange> _leaveRanges(List<DateTime> dates) {
    final result = <_DateRange>[];
    if (dates.isEmpty) return result;
    var start = dates.first;
    var previous = dates.first;
    for (final date in dates.skip(1)) {
      final next =
          DateTime(previous.year, previous.month, previous.day + 1);
      if (isSameDay(next, date)) {
        previous = date;
        continue;
      }
      result.add(_DateRange(start, previous));
      start = date;
      previous = date;
    }
    result.add(_DateRange(start, previous));
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final leaveDates = state.entries.values
        .where((entry) => entry.isLeave)
        .map((entry) => parseDateKey(entry.date))
        .toList(growable: false)
      ..sort();
    final ranges = _leaveRanges(leaveDates);
    final weekendBreaks = state.entries.values
        .where((entry) => entry.weekendBreak != null)
        .map((entry) => entry.weekendBreak!)
        .toList(growable: false)
      ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
    final totalWork =
        state.entries.values.fold<int>(0, (sum, e) => sum + e.workMinutes);
    final totalDriving =
        state.entries.values.fold<int>(0, (sum, e) => sum + e.drivingMinutes);
    final totalBreaks = state.entries.values
        .fold<int>(0, (sum, e) => sum + e.totalBreakMinutes);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Szczegóły',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Text(
                        'Urlopy i pauzy weekendowe',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: onClose),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _Stat(label: 'Praca', value: formatDuration(totalWork)),
                const SizedBox(width: 8),
                _Stat(label: 'Jazda', value: formatDuration(totalDriving)),
                const SizedBox(width: 8),
                _Stat(label: 'Pauzy', value: formatDuration(totalBreaks)),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Urlopy (${leaveDates.length} dni)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (ranges.isEmpty)
              const Text(
                'Brak oznaczonych urlopów.',
                style: TextStyle(color: Colors.grey),
              )
            else
              ...ranges.map(
                (range) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.beach_access, color: Colors.deepOrange),
                    title: Text(
                      'od ${formatDateWithWeekday(range.start)} '
                      'do ${formatDateWithWeekday(range.end)}',
                    ),
                    subtitle: Text(
                      '${range.days} ${range.days == 1 ? 'dzień' : 'dni'}',
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            Text(
              'Pauzy weekendowe (${weekendBreaks.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (weekendBreaks.isEmpty)
              const Text(
                'Brak pauz weekendowych.',
                style: TextStyle(color: Colors.grey),
              )
            else
              ...weekendBreaks.map(
                (weekend) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(Icons.weekend, color: Colors.deepPurple),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Od: ${formatDateWithWeekday(weekend.startDateTime)} '
                                '${formatTimeMinutes(weekend.startMinutes)}',
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Do: ${formatDateWithWeekday(weekend.endDateTime)} '
                                '${formatTimeMinutes(weekend.endMinutes)}',
                              ),
                            ],
                          ),
                        ),
                        Text(
                          formatDuration(weekend.totalMinutes),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.indigo.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.indigo)),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
