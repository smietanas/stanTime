import '../utils/time_utils.dart';

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.round();
  return 0;
}

int? _asIntOrNull(dynamic value) {
  if (value == null) return null;
  return _asInt(value);
}

class OtherBreak {
  int minutes;
  String note;

  OtherBreak({this.minutes = 0, this.note = ''});

  OtherBreak.from(OtherBreak other)
      : minutes = other.minutes,
        note = other.note;

  factory OtherBreak.fromJson(Map<String, dynamic> json) => OtherBreak(
        minutes: _asInt(json['minutes']),
        note: json['note']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {'minutes': minutes, 'note': note};

  bool get isEmpty => minutes == 0 && note.trim().isEmpty;
}

class WeekendBreak {
  String startDay;
  int startMinutes;
  String endDay;
  int endMinutes;

  WeekendBreak({
    required this.startDay,
    required this.startMinutes,
    required this.endDay,
    required this.endMinutes,
  });

  WeekendBreak.from(WeekendBreak other)
      : startDay = other.startDay,
        startMinutes = other.startMinutes,
        endDay = other.endDay,
        endMinutes = other.endMinutes;

  factory WeekendBreak.fromJson(Map<String, dynamic> json) => WeekendBreak(
        startDay: json['startDay']?.toString() ?? '',
        startMinutes: _asInt(json['startMinutes']),
        endDay: json['endDay']?.toString() ?? '',
        endMinutes: _asInt(json['endMinutes']),
      );

  Map<String, dynamic> toJson() => {
        'startDay': startDay,
        'startMinutes': startMinutes,
        'endDay': endDay,
        'endMinutes': endMinutes,
      };

  DateTime get startDateTime {
    final date = parseDateKey(startDay);
    return DateTime(date.year, date.month, date.day, startMinutes ~/ 60,
        startMinutes % 60);
  }

  DateTime get endDateTime {
    final date = parseDateKey(endDay);
    return DateTime(date.year, date.month, date.day, endMinutes ~/ 60,
        endMinutes % 60);
  }

  int get totalMinutes {
    final difference = endDateTime.difference(startDateTime).inMinutes;
    return difference > 0 ? difference : 0;
  }

  String get label =>
      '${formatDateWithWeekday(startDateTime)} ${formatTimeMinutes(startMinutes)}'
      ' → ${formatDateWithWeekday(endDateTime)} ${formatTimeMinutes(endMinutes)}';
}

class DayEntry {
  String date;
  int? startMinutes;
  int? endMinutes;
  int drivingMinutes;
  int break45Count;
  int dailyBreakMinutes;
  OtherBreak otherBreak;
  bool isLeave;
  WeekendBreak? weekendBreak;

  DayEntry({
    required this.date,
    this.startMinutes,
    this.endMinutes,
    this.drivingMinutes = 0,
    this.break45Count = 0,
    this.dailyBreakMinutes = 0,
    OtherBreak? otherBreak,
    this.isLeave = false,
    this.weekendBreak,
  }) : otherBreak = otherBreak ?? OtherBreak();

  DayEntry.from(DayEntry other)
      : date = other.date,
        startMinutes = other.startMinutes,
        endMinutes = other.endMinutes,
        drivingMinutes = other.drivingMinutes,
        break45Count = other.break45Count,
        dailyBreakMinutes = other.dailyBreakMinutes,
        otherBreak = OtherBreak.from(other.otherBreak),
        isLeave = other.isLeave,
        weekendBreak = other.weekendBreak == null
            ? null
            : WeekendBreak.from(other.weekendBreak!);

  factory DayEntry.fromJson(Map<String, dynamic> json) {
    final rawWeekend = json['weekendBreak'];
    return DayEntry(
      date: json['date']?.toString() ?? '',
      startMinutes: _asIntOrNull(json['startMinutes']),
      endMinutes: _asIntOrNull(json['endMinutes']),
      drivingMinutes: _asInt(json['drivingMinutes']),
      break45Count: _asInt(json['break45Count']),
      dailyBreakMinutes: _asInt(json['dailyBreakMinutes']),
      otherBreak: json['otherBreak'] is Map<String, dynamic>
          ? OtherBreak.fromJson(json['otherBreak'] as Map<String, dynamic>)
          : OtherBreak(),
      isLeave: json['isLeave'] == true,
      weekendBreak: rawWeekend is Map<String, dynamic>
          ? WeekendBreak.fromJson(rawWeekend)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date,
        'startMinutes': startMinutes,
        'endMinutes': endMinutes,
        'drivingMinutes': drivingMinutes,
        'break45Count': break45Count,
        'dailyBreakMinutes': dailyBreakMinutes,
        'otherBreak': otherBreak.toJson(),
        'isLeave': isLeave,
        'weekendBreak': weekendBreak?.toJson(),
      };

  int get workMinutes {
    if (isLeave || startMinutes == null || endMinutes == null) return 0;
    var difference = endMinutes! - startMinutes!;
    if (difference <= 0) difference += 24 * 60;
    return difference;
  }

  int get break45Minutes => break45Count * 45;

  int get nightBreakMinutes => dailyBreakMinutes;

  int get totalBreakMinutes =>
      break45Minutes + dailyBreakMinutes + otherBreak.minutes;

  bool get hasData =>
      startMinutes != null ||
      endMinutes != null ||
      drivingMinutes != 0 ||
      break45Count != 0 ||
      dailyBreakMinutes != 0 ||
      !otherBreak.isEmpty ||
      isLeave ||
      weekendBreak != null;
}
