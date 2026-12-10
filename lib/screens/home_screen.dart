import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/app_state.dart';
import '../models/day_entry.dart';
import '../components/update_gate.dart';
import '../services/export_service.dart';
import '../services/storage_service.dart';
import '../utils/time_utils.dart';
import '../version.dart' as app_version;
import 'day_editor.dart';
import 'details_screen.dart';
import 'week_summary.dart';

class HomeScreen extends StatefulWidget {
  final AppState initialState;

  const HomeScreen({super.key, required this.initialState});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late AppState _state;
  late DateTime _month;
  DateTime _selectedDay = DateTime.now();
  bool _rangeMode = false;
  DateTime? _rangeStart;
  final Stream<DateTime> _clock = Stream.periodic(
    const Duration(seconds: 1),
    (_) => DateTime.now(),
  );

  @override
  void initState() {
    super.initState();
    _state = widget.initialState;
    _month = DateTime(DateTime.now().year, DateTime.now().month);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      UpdateGate.requestCheck();
    });
  }

  Future<void> _update(AppState next) async {
    setState(() => _state = next);
    try {
      await StorageService().save(next);
    } catch (_) {
      _snack('Nie udało się zapisać danych na urządzeniu');
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  bool _rangeIsAllLeave(DateTime from, DateTime to) {
    var day = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);
    while (!day.isAfter(end)) {
      if (_state.entries[dateKey(day)]?.isLeave != true) return false;
      day = day.add(const Duration(days: 1));
    }
    return true;
  }

  void _onDayTap(DateTime day) {
    if (_rangeMode) {
      if (_rangeStart == null) {
        setState(() => _rangeStart = day);
        return;
      }
      final start = _rangeStart!;
      final from = start.isBefore(day) ? start : day;
      final to = start.isBefore(day) ? day : start;
      final remove = _rangeIsAllLeave(from, to);
      _update(_state.withLeaveRange(from, to, !remove));
      setState(() => _rangeStart = null);
      _snack(
        '${remove ? 'Usunięto urlop' : 'Urlop'}: '
        '${formatDatePl(from)} – ${formatDatePl(to)}',
      );
      return;
    }
    setState(() => _selectedDay = day);
    _showPovDialog(day);
  }

  Future<void> _showPovDialog(DateTime day) async {
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(formatDateWithWeekday(day)),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop('day'),
            child: const ListTile(
              leading: Icon(Icons.calendar_today),
              title: Text('Widok dzień'),
              subtitle: Text('Godziny, jazda, pauzy, urlop'),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop('week'),
            child: const ListTile(
              leading: Icon(Icons.calendar_month),
              title: Text('Widok tydzień'),
              subtitle: Text('Statystyki całego tygodnia'),
            ),
          ),
        ],
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'day') {
      _openDayEditor(day);
    } else {
      _openWeekSummary(day);
    }
  }

  void _openDayEditor(DateTime day) {
    final key = dateKey(day);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => DayEditor(
        initial: _state.entryFor(day),
        onSave: (entry) {
          Navigator.of(context).pop();
          _update(_state.withEntry(entry));
          _snack('Dzień został poprawnie zapisany');
        },
        onDelete: () {
          Navigator.of(context).pop();
          if (!_state.entries.containsKey(key)) return;
          final copy = Map<String, DayEntry>.from(_state.entries)..remove(key);
          _update(AppState(entries: copy));
        },
      ),
    );
  }

  void _openWeekSummary(DateTime day) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => WeekSummary(
        state: _state,
        anchor: day,
        onClose: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _applyDetailsChange(AppState next) async {
    if (context.mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
    await _update(next);
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openDetails();
    });
  }

  Future<void> _editLeaveRange(LeaveRange range) async {
    var start = DateTime(range.start.year, range.start.month, range.start.day);
    var end = DateTime(range.end.year, range.end.month, range.end.day);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Edytuj urlop'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text('Od: ${formatDatePl(start)}'),
                trailing: TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: dialogContext,
                      initialDate: start,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (!dialogContext.mounted || picked == null) return;
                    setDialogState(() => start = DateTime(
                          picked.year,
                          picked.month,
                          picked.day,
                        ));
                  },
                  child: const Text('Zmień'),
                ),
              ),
              ListTile(
                title: Text('Do: ${formatDatePl(end)}'),
                trailing: TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: dialogContext,
                      initialDate: end,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (!dialogContext.mounted || picked == null) return;
                    setDialogState(() => end = DateTime(
                          picked.year,
                          picked.month,
                          picked.day,
                        ));
                  },
                  child: const Text('Zmień'),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Anuluj'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Zapisz'),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !mounted) return;
    if (end.isBefore(start)) {
      final temporary = start;
      start = end;
      end = temporary;
    }
    var next = _state.withLeaveRange(range.start, range.end, false);
    next = next.withLeaveRange(start, end, true);
    await _applyDetailsChange(next);
  }

  void _openDetails() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => DetailsScreen(
        state: _state,
        onClose: () => Navigator.of(context).pop(),
        onEditLeave: _editLeaveRange,
        onDeleteLeave: (range) =>
            _applyDetailsChange(_state.withLeaveRange(range.start, range.end, false)),
        onEditWeekend: (entry) {
          Navigator.of(context).pop();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _openDayEditor(parseDateKey(entry.date));
          });
        },
        onDeleteWeekend: (entry) {
          final updated = DayEntry.from(entry)..weekendBreak = null;
          _applyDetailsChange(_state.withEntry(updated));
        },
      ),
    );
  }

  Widget _header() {
    final today = DateTime.now();
    final entry = _state.entryFor(today);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.indigo.shade900, Colors.teal.shade700],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_shipping, size: 52, color: Colors.white),
          const SizedBox(width: 14),
          Expanded(
            child: StreamBuilder<DateTime>(
              stream: _clock,
              initialData: today,
              builder: (context, snapshot) {
                final now = snapshot.data ?? today;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatDateWithWeekday(now),
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    Text(
                      '${formatTimeMinutes(now.hour * 60 + now.minute)}:${now.second.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('Dziś praca', style: TextStyle(color: Colors.white70, fontSize: 12)),
              Text(
                formatDuration(entry.workMinutes),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text('Jazda', style: TextStyle(color: Colors.white70, fontSize: 12)),
              Text(
                formatDuration(entry.drivingMinutes),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _monthControls() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => setState(() {
            _month = DateTime(_month.year, _month.month - 1);
          }),
        ),
        Expanded(
          child: Text(
            '${kMonthNames[_month.month - 1]} ${_month.year}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: () => setState(() {
            _month = DateTime(_month.year, _month.month + 1);
          }),
        ),
        TextButton(
          onPressed: () {
            final now = DateTime.now();
            setState(() => _month = DateTime(now.year, now.month));
          },
          child: const Text('Dziś'),
        ),
      ],
    );
  }

  Widget _rangeControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              _rangeMode ? Icons.flight_takeoff : Icons.touch_app,
              color: _rangeMode ? Colors.deepOrange : Colors.indigo,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _rangeMode
                    ? 'Zaznacz pierwszy i ostatni dzień urlopu '
                        '(ponowne zaznaczenie tego samego okresu usunie urlop)'
                    : 'Kliknij dzień, aby wybrać widok dzień / tydzień',
                style: const TextStyle(fontSize: 13),
              ),
            ),
            const Text('Tryb urlopu', style: TextStyle(fontSize: 12)),
            Switch(
              value: _rangeMode,
              onChanged: (value) => setState(() {
                _rangeMode = value;
                _rangeStart = null;
              }),
            ),
          ],
        ),
        if (_rangeMode && _rangeStart != null)
          Padding(
            padding: const EdgeInsets.only(left: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Od: ${formatDateWithWeekday(_rangeStart!)} — kliknij dzień końcowy',
                  style: const TextStyle(color: Colors.deepOrange),
                ),
                TextButton(
                  onPressed: () => setState(() => _rangeStart = null),
                  child: const Text('Wyczyść zaznaczenie'),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static const _leaveColors = <Color>[
    Color(0x338B5CF6),
    Color(0x3322C55E),
    Color(0x333B82F6),
    Color(0x33F59E0B),
    Color(0x3314B8A6),
  ];

  static const _leaveBorderColors = <Color>[
    Color(0xFF7C3AED),
    Color(0xFF16A34A),
    Color(0xFF2563EB),
    Color(0xFFD97706),
    Color(0xFF0D9488),
  ];

  Map<String, int> _leaveColorIndexes() {
    final dates = _state.entries.values
        .where((entry) => entry.isLeave)
        .map((entry) => parseDateKey(entry.date))
        .toList()
      ..sort();
    if (dates.isEmpty) return <String, int>{};

    final ranges = <LeaveRange>[];
    var start = dates.first;
    var previous = dates.first;
    for (final date in dates.skip(1)) {
      final next = DateTime(previous.year, previous.month, previous.day + 1);
      if (isSameDay(next, date)) {
        previous = date;
        continue;
      }
      ranges.add(LeaveRange(start, previous));
      start = date;
      previous = date;
    }
    ranges.add(LeaveRange(start, previous));
    ranges.sort((a, b) => a.start.compareTo(b.start));

    final groups = <List<LeaveRange>>[];
    for (final range in ranges) {
      final matching = groups
          .where(
            (group) => group.any(
              (other) =>
                  !range.end.isBefore(other.start) &&
                  !other.end.isBefore(range.start),
            ),
          )
          .toList(growable: false);
      if (matching.isEmpty) {
        groups.add(<LeaveRange>[range]);
        continue;
      }
      final merged = <LeaveRange>[range];
      for (final group in matching) {
        merged.addAll(group);
        groups.remove(group);
      }
      groups.add(merged);
    }

    final result = <String, int>{};
    for (var index = 0; index < groups.length; index++) {
      for (final range in groups[index]) {
        var day = range.start;
        while (!day.isAfter(range.end)) {
          result[dateKey(day)] = index;
          day = day.add(const Duration(days: 1));
        }
      }
    }
    return result;
  }

  Widget _dayCell(DateTime day, Map<String, int> leaveColors) {
    final entry = _state.entries[dateKey(day)];
    final isLeave = entry?.isLeave ?? false;
    final leaveIndex = leaveColors[dateKey(day)];
    final isRangeStart = _rangeStart != null && isSameDay(day, _rangeStart!);
    Color background = Colors.transparent;
    Color textColor = Colors.black87;
    if (day.weekday == 7) {
      background = Colors.red.shade200;
      textColor = Colors.red.shade900;
    } else if (day.weekday == 6) {
      background = Colors.yellow.shade200;
      textColor = Colors.orange.shade900;
    }
    if (leaveIndex != null) {
      background = _leaveColors[leaveIndex % _leaveColors.length];
      textColor = _leaveBorderColors[leaveIndex % _leaveBorderColors.length];
    }
    if (isRangeStart) {
      background = Colors.deepOrange.shade300;
      textColor = Colors.white;
    }
    final isSelected = isSameDay(day, _selectedDay) && !_rangeMode;
    Border? border;
    if (isSelected) {
      border = Border.all(color: Colors.indigo, width: 2);
    } else if (leaveIndex != null) {
      border = Border.all(
        color: _leaveBorderColors[leaveIndex % _leaveBorderColors.length],
        width: 2,
      );
    }

    return AspectRatio(
      aspectRatio: 1,
      child: InkWell(
        onTap: () => _onDayTap(day),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(10),
            border: border,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${day.day}',
                style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
              ),
              if (isLeave)
                Icon(Icons.flight_takeoff, size: 13, color: textColor)
              else if (entry != null && entry.hasData)
                Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: Colors.indigo,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _calendar() {
    final leaveColors = _leaveColorIndexes();
    final first = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final offset = first.weekday - 1;
    final cells = <Widget>[
      ...List<Widget>.generate(offset, (_) => const SizedBox.shrink()),
      ...List<Widget>.generate(daysInMonth, (index) {
        final day = DateTime(_month.year, _month.month, index + 1);
        return _dayCell(day, leaveColors);
      }),
    ];
    while (cells.length % 7 != 0) {
      cells.add(const SizedBox.shrink());
    }
    return Column(
      children: [
        Row(
          children: kWeekdayShort
              .map(
                (label) => Expanded(
                  child: Center(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              )
              .toList(growable: false),
        ),
        const SizedBox(height: 4),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: cells,
        ),
      ],
    );
  }

  void _showExportDialog() {
    final json = _state.toExportText();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eksport danych'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              json,
              style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Zamknij'),
          ),
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: json));
              if (context.mounted) Navigator.of(context).pop();
              _snack('Skopiowano do schowka');
            },
            child: const Text('Kopiuj'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await ExportService.share(json);
                if (context.mounted) Navigator.of(context).pop();
              } catch (_) {
                _snack('Nie udało się udostępnić danych');
              }
            },
            child: const Text('Udostępnij'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                await ExportService.sendByEmail(json);
                if (context.mounted) Navigator.of(context).pop();
              } catch (_) {
                _snack('Nie udało się otworzyć poczty');
              }
            },
            child: const Text('E-mail'),
          ),
        ],
      ),
    );
  }

  void _showImportDialog() {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Import danych'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.file_open),
                  label: const Text('Wybierz plik JSON'),
                  onPressed: () async {
                    try {
                      final text = await ExportService.pickBackupFile();
                      if (!context.mounted) return;
                      if (text != null) _applyImport(text, context);
                    } catch (_) {
                      _snack('Nie udało się odczytać pliku');
                    }
                  },
                ),
                const SizedBox(height: 12),
                const Text('lub wklej dane z e-maila:'),
                const SizedBox(height: 8),
                TextField(
                  controller: controller,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Wklej JSON',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Anuluj'),
            ),
            FilledButton(
              onPressed: () => _applyImport(controller.text, context),
              child: const Text('Wczytaj'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _applyImport(String text, BuildContext dialogContext) async {
    try {
      final imported = AppState.fromExportText(text);
      if (!dialogContext.mounted) return;
      Navigator.of(dialogContext).pop();
      await _update(imported);
      _snack('Wczytano ${imported.entries.length} dni');
    } catch (_) {
      _snack('Nieprawidłowe dane — nie udało się wczytać');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('stanTime'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.summarize, size: 20),
            label: const Text('Szczegóły'),
            onPressed: _openDetails,
          ),
          TextButton.icon(
            icon: const Icon(Icons.system_update_alt, size: 20),
            label: const Text('Aktualizuj'),
            onPressed: () => UpdateGate.requestCheck(showResult: true),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(),
            const SizedBox(height: 18),
            _monthControls(),
            _rangeControls(),
            const SizedBox(height: 8),
            _calendar(),
            const SizedBox(height: 16),
            const Text(
              'Sobota — żółty, niedziela — czerwony, urlop — kolorowy z obwódką.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.ios_share, size: 18),
                    label: const Text('Eksport / e-mail'),
                    onPressed: _showExportDialog,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.file_upload, size: 18),
                    label: const Text('Import'),
                    onPressed: _showImportDialog,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Wersja ${app_version.appVersion} (${app_version.appBuildNumber})',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
