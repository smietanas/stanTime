import 'package:flutter/material.dart';

import '../models/day_entry.dart';
import '../utils/time_utils.dart';

class DayEditor extends StatefulWidget {
  final DayEntry initial;
  final ValueChanged<DayEntry> onSave;
  final VoidCallback onDelete;

  const DayEditor({
    super.key,
    required this.initial,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<DayEditor> createState() => _DayEditorState();
}

class _DayEditorState extends State<DayEditor> {
  late DayEntry _entry;
  late TextEditingController _driving;
  late TextEditingController _dailyBreak;
  late TextEditingController _otherMinutes;
  late TextEditingController _otherNote;
  late bool _otherEnabled;

  @override
  void initState() {
    super.initState();
    _entry = DayEntry.from(widget.initial);
    _driving = TextEditingController(
      text: _entry.drivingMinutes == 0 ? '' : hoursLabel(_entry.drivingMinutes),
    );
    _dailyBreak = TextEditingController(
      text: _entry.dailyBreakMinutes == 0
          ? ''
          : hoursLabel(_entry.dailyBreakMinutes),
    );
    _otherMinutes = TextEditingController(
      text: _entry.otherBreak.minutes == 0
          ? ''
          : hoursLabel(_entry.otherBreak.minutes),
    );
    _otherNote = TextEditingController(text: _entry.otherBreak.note);
    _otherEnabled = !_entry.otherBreak.isEmpty;
  }

  @override
  void dispose() {
    _driving.dispose();
    _dailyBreak.dispose();
    _otherMinutes.dispose();
    _otherNote.dispose();
    super.dispose();
  }

  void _save() {
    _entry
      ..drivingMinutes = parseHoursText(_driving.text) ?? 0
      ..dailyBreakMinutes = parseHoursText(_dailyBreak.text) ?? 0
      ..otherBreak = _otherEnabled
          ? OtherBreak(
              minutes: parseHoursText(_otherMinutes.text) ?? 0,
              note: _otherNote.text.trim(),
            )
          : OtherBreak();
    widget.onSave(_entry);
  }

  Future<void> _pickTime(bool isStart) async {
    final current = isStart ? _entry.startMinutes : _entry.endMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: current == null
          ? TimeOfDay(hour: isStart ? 8 : 16, minute: 0)
          : TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;
    setState(() {
      final minutes = picked.hour * 60 + picked.minute;
      if (isStart) {
        _entry.startMinutes = minutes;
      } else {
        _entry.endMinutes = minutes;
      }
    });
  }

  Future<void> _pickWeekendDate(bool isStart) async {
    final weekend = _entry.weekendBreak;
    if (weekend == null) return;
    final initial = parseDateKey(isStart ? weekend.startDay : weekend.endDay);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      final key = dateKey(picked);
      if (isStart) {
        weekend.startDay = key;
      } else {
        weekend.endDay = key;
      }
    });
  }

  Future<void> _pickWeekendTime(bool isStart) async {
    final weekend = _entry.weekendBreak;
    if (weekend == null) return;
    final current = isStart ? weekend.startMinutes : weekend.endMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;
    setState(() {
      final minutes = picked.hour * 60 + picked.minute;
      if (isStart) {
        weekend.startMinutes = minutes;
      } else {
        weekend.endMinutes = minutes;
      }
    });
  }

  Widget _timeTile(String label, int? minutes, VoidCallback onPick,
      VoidCallback onClear) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(onPressed: onPick, child: Text(minutes == null ? 'Ustaw' : formatTimeMinutes(minutes))),
          IconButton(
            icon: const Icon(Icons.clear, size: 18),
            tooltip: 'Wyczyść',
            onPressed: minutes == null ? null : onClear,
          ),
        ],
      ),
    );
  }

  Widget _hoursField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        suffixText: 'h',
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _weekendPart(String label, String day, int minutes,
      Future<void> Function() onDate, Future<void> Function() onTime) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(formatDateWithWeekday(parseDateKey(day))),
            Text(formatTimeMinutes(minutes)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              children: [
                TextButton(onPressed: onDate, child: const Text('Dzień')),
                TextButton(onPressed: onTime, child: const Text('Godzina')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final date = parseDateKey(_entry.date);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formatDateWithWeekday(date),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: 'Usuń wpis',
          onPressed: widget.onDelete,
        ),
        IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Zamknij',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final weekend = _entry.weekendBreak;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(context),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Dzień urlopowy'),
              subtitle: const Text('Pozostałe pola są wtedy wyłączone'),
              value: _entry.isLeave,
              onChanged: (value) => setState(() => _entry.isLeave = value ?? false),
            ),
            Opacity(
              opacity: _entry.isLeave ? 0.45 : 1,
              child: AbsorbPointer(
                absorbing: _entry.isLeave,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _timeTile(
                      'Godzina rozpoczęcia pracy',
                      _entry.startMinutes,
                      () => _pickTime(true),
                      () => setState(() => _entry.startMinutes = null),
                    ),
                    _timeTile(
                      'Godzina zakończenia pracy',
                      _entry.endMinutes,
                      () => _pickTime(false),
                      () => setState(() => _entry.endMinutes = null),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Dzienny czas pracy'),
                          Text(
                            formatDuration(_entry.workMinutes),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    _hoursField('Dzienny czas jazdy', _driving),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('Pauzy 45 min'),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: _entry.break45Count == 0
                              ? null
                              : () => setState(() => _entry.break45Count--),
                        ),
                        Text('${_entry.break45Count}'),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () => setState(() => _entry.break45Count++),
                        ),
                        Text(formatDuration(_entry.break45Minutes)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _hoursField('Pauzy dzienne', _dailyBreak),
                    const SizedBox(height: 12),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Dodatkowa pauza z notatką'),
                      value: _otherEnabled,
                      onChanged: (value) => setState(() => _otherEnabled = value ?? false),
                    ),
                    if (_otherEnabled) ...[
                      _hoursField('Czas dodatkowej pauzy', _otherMinutes),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _otherNote,
                        decoration: const InputDecoration(
                          labelText: 'Notatka do pauzy',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 2,
                      ),
                    ],
                    const SizedBox(height: 16),
                    const Divider(),
                    Row(
                      children: [
                        const Text(
                          'Pauza weekendowa',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        if (weekend == null)
                          TextButton.icon(
                            icon: const Icon(Icons.add),
                            label: const Text('Dodaj'),
                            onPressed: () {
                              final day = parseDateKey(_entry.date);
                              setState(() {
                                _entry.weekendBreak = WeekendBreak(
                                  startDay: _entry.date,
                                  startMinutes: 16 * 60,
                                  endDay: dateKey(day.add(const Duration(days: 3))),
                                  endMinutes: 11 * 60,
                                );
                              });
                            },
                          )
                        else
                          TextButton.icon(
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Usuń'),
                            onPressed: () =>
                                setState(() => _entry.weekendBreak = null),
                          ),
                      ],
                    ),
                    if (weekend != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _weekendPart('Od', weekend.startDay, weekend.startMinutes,
                              () => _pickWeekendDate(true), () => _pickWeekendTime(true)),
                          const SizedBox(width: 10),
                          _weekendPart('Do', weekend.endDay, weekend.endMinutes,
                              () => _pickWeekendDate(false), () => _pickWeekendTime(false)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('Łącznie: ${formatDuration(weekend.totalMinutes)}'),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Anuluj'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _save,
                    child: const Text('Zapisz dzień'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
