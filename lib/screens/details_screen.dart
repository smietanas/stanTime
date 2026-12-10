import 'package:flutter/material.dart';

import '../models/app_state.dart';
import '../models/day_entry.dart';
import '../utils/time_utils.dart';

class LeaveRange {
  final DateTime start;
  final DateTime end;

  const LeaveRange(this.start, this.end);

  int get days => end.difference(start).inDays + 1;
}

class DetailsScreen extends StatelessWidget {
  final AppState state;
  final VoidCallback onClose;
  final ValueChanged<LeaveRange> onEditLeave;
  final ValueChanged<LeaveRange> onDeleteLeave;
  final ValueChanged<DayEntry> onEditWeekend;
  final ValueChanged<DayEntry> onDeleteWeekend;

  const DetailsScreen({
    super.key,
    required this.state,
    required this.onClose,
    required this.onEditLeave,
    required this.onDeleteLeave,
    required this.onEditWeekend,
    required this.onDeleteWeekend,
  });

  List<LeaveRange> _leaveRanges(List<DateTime> dates) {
    final result = <LeaveRange>[];
    if (dates.isEmpty) return result;
    var start = dates.first;
    var previous = dates.first;
    for (final date in dates.skip(1)) {
      final next = DateTime(previous.year, previous.month, previous.day + 1);
      if (isSameDay(next, date)) {
        previous = date;
        continue;
      }
      result.add(LeaveRange(start, previous));
      start = date;
      previous = date;
    }
    result.add(LeaveRange(start, previous));
    return result;
  }

  void _showActions(
    BuildContext context, {
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.indigo),
              title: const Text('Edytuj'),
              onTap: () {
                Navigator.of(context).pop();
                onEdit();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Usuń'),
              onTap: () {
                Navigator.of(context).pop();
                onDelete();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final leaveDates = state.entries.values
        .where((entry) => entry.isLeave)
        .map((entry) => parseDateKey(entry.date))
        .toList(growable: false)
      ..sort();
    final ranges = _leaveRanges(leaveDates);
    final weekendEntries = state.entries.values
        .where((entry) => entry.weekendBreak != null)
        .toList(growable: false)
      ..sort((a, b) => a.weekendBreak!.startDateTime
          .compareTo(b.weekendBreak!.startDateTime));
    final totalWork =
        state.entries.values.fold<int>(0, (sum, e) => sum + e.workMinutes);
    final totalDriving =
        state.entries.values.fold<int>(0, (sum, e) => sum + e.drivingMinutes);
    final totalBreaks45 = state.entries.values
        .fold<int>(0, (sum, e) => sum + e.break45Minutes);
    final totalNightBreaks = state.entries.values
        .fold<int>(0, (sum, e) => sum + e.nightBreakMinutes);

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
                        'Przytrzymaj wpis, aby edytować lub usunąć',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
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
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _Stat(label: 'Pauzy 45 min', value: formatDuration(totalBreaks45)),
                const SizedBox(width: 8),
                _Stat(label: 'Pauzy nocne', value: formatDuration(totalNightBreaks)),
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
                (range) => InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onLongPress: () => _showActions(
                    context,
                    onEdit: () => onEditLeave(range),
                    onDelete: () => onDeleteLeave(range),
                  ),
                  child: Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.flight_takeoff,
                        color: Colors.deepOrange,
                      ),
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
              ),
            const SizedBox(height: 20),
            Text(
              'Pauzy weekendowe (${weekendEntries.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (weekendEntries.isEmpty)
              const Text(
                'Brak pauz weekendowych.',
                style: TextStyle(color: Colors.grey),
              )
            else
              ...weekendEntries.map((entry) {
                final weekend = entry.weekendBreak!;
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onLongPress: () => _showActions(
                    context,
                    onEdit: () => onEditWeekend(entry),
                    onDelete: () => onDeleteWeekend(entry),
                  ),
                  child: Card(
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
                );
              }),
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
