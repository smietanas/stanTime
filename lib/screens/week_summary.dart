import 'package:flutter/material.dart';

import '../models/app_state.dart';
import '../utils/time_utils.dart';

class WeekSummary extends StatelessWidget {
  final AppState state;
  final DateTime anchor;
  final VoidCallback onClose;

  const WeekSummary({
    super.key,
    required this.state,
    required this.anchor,
    required this.onClose,
  });

  String _compactDuration(int minutes) =>
      formatDuration(minutes).replaceFirst(' h', 'h');

  @override
  Widget build(BuildContext context) {
    final monday = mondayOf(anchor);
    final sunday = monday.add(const Duration(days: 6));
    final days = List<DateTime>.generate(
      7,
      (index) => monday.add(Duration(days: index)),
    );
    final entries = days.map(state.entryFor).toList(growable: false);
    final work = entries.fold<int>(0, (sum, entry) => sum + entry.workMinutes);
    final driving = entries.fold<int>(0, (sum, entry) => sum + entry.drivingMinutes);
    final breaks45 =
        entries.fold<int>(0, (sum, entry) => sum + entry.break45Minutes);
    final nightBreaks =
        entries.fold<int>(0, (sum, entry) => sum + entry.nightBreakMinutes);
    final weekendBreaks = state.entries.values
        .where((entry) =>
            entry.weekendBreak != null &&
            dateKey(mondayOf(entry.weekendBreak!.startDateTime)) == dateKey(monday))
        .map((entry) => entry.weekendBreak!)
        .toList(growable: false);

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
                        'Widok tydzień',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        '${formatDatePl(monday)} – ${formatDatePl(sunday)}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: onClose,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _StatCard(label: 'Czas pracy', value: formatDuration(work), color: Colors.indigo),
                const SizedBox(width: 8),
                _StatCard(label: 'Czas jazdy', value: formatDuration(driving), color: Colors.teal),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _StatCard(label: 'Pauzy 45 min', value: formatDuration(breaks45), color: Colors.orange),
                const SizedBox(width: 8),
                _StatCard(label: 'Pauzy nocne', value: formatDuration(nightBreaks), color: Colors.deepPurple),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Pauzy weekendowe w tym tygodniu',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (weekendBreaks.isEmpty)
              const Text(
                'Brak pauz weekendowych rozpoczętych w tym tygodniu.',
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
            const SizedBox(height: 18),
            Text(
              'Dni tygodnia',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ...List.generate(7, (index) {
              final day = days[index];
              final entry = entries[index];
              return ListTile(
                dense: true,
                leading: SizedBox(
                  width: 42,
                  child: Text(
                    weekdayShort(day),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: day.weekday == 7
                          ? Colors.red
                          : day.weekday == 6
                              ? Colors.orange.shade800
                              : null,
                    ),
                  ),
                ),
                title: Text(formatDatePl(day)),
                subtitle: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: entry.isLeave
                      ? [
                          const _TimeChip(text: 'Urlop', color: Colors.deepOrange),
                        ]
                      : [
                          _TimeChip(
                            text: 'Praca ${_compactDuration(entry.workMinutes)}',
                            color: Colors.indigo,
                          ),
                          _TimeChip(
                            text: 'Jazda ${_compactDuration(entry.drivingMinutes)}',
                            color: Colors.teal,
                          ),
                          _TimeChip(
                            text: 'Pauzy 45 ${_compactDuration(entry.break45Minutes)}',
                            color: Colors.orange.shade800,
                          ),
                          _TimeChip(
                            text: 'Nocne ${_compactDuration(entry.nightBreakMinutes)}',
                            color: Colors.deepPurple,
                          ),
                        ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  final String text;
  final Color color;

  const _TimeChip({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        border: Border.all(color: color.withValues(alpha: 0.45)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 11, color: color)),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
