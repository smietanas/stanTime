import 'package:flutter_test/flutter_test.dart';

import 'package:stan_time/models/app_state.dart';
import 'package:stan_time/models/day_entry.dart';

void main() {
  test('export and import preserve all fields', () {
    final entry = DayEntry(
      date: '2026-12-04',
      startMinutes: 8 * 60,
      endMinutes: 17 * 60,
      drivingMinutes: 150,
      break45Count: 2,
      dailyBreakMinutes: 45,
      otherBreak: OtherBreak(minutes: 30, note: 'kawa'),
      weekendBreak: WeekendBreak(
        startDay: '2026-12-04',
        startMinutes: 16 * 60,
        endDay: '2026-12-07',
        endMinutes: 11 * 60,
      ),
    );
    final state = AppState().withEntry(entry);
    final restored = AppState.fromExportText(state.toExportText());
    final copy = restored.entries['2026-12-04']!;

    expect(copy.workMinutes, 9 * 60);
    expect(copy.drivingMinutes, 150);
    expect(copy.break45Minutes, 90);
    expect(copy.nightBreakMinutes, 45);
    expect(copy.totalBreakMinutes, 165);
    expect(copy.otherBreak.note, 'kawa');
    expect(copy.weekendBreak!.totalMinutes, 67 * 60);
  });

  test('leave range marks every day in range', () {
    final state = AppState().withLeaveRange(
      DateTime(2026, 12, 4),
      DateTime(2026, 12, 7),
      true,
    );

    expect(state.entries.length, 4);
    expect(state.entries.values.every((entry) => entry.isLeave), isTrue);
    expect(state.entryFor(DateTime(2026, 12, 5)).workMinutes, 0);
  });
  test('leave range removal keeps other day data', () {
    final marked = AppState().withLeaveRange(
      DateTime(2026, 12, 4),
      DateTime(2026, 12, 7),
      true,
    );
    final withData = marked.withEntry(
      DayEntry(date: '2026-12-05', drivingMinutes: 120, isLeave: true),
    );
    final cleared = withData.withLeaveRange(
      DateTime(2026, 12, 4),
      DateTime(2026, 12, 7),
      false,
    );

    expect(cleared.entries.values.every((entry) => !entry.isLeave), isTrue);
    expect(cleared.entries['2026-12-05']!.drivingMinutes, 120);
  });
}
