import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'medicine.dart';

enum ScheduleType {
  intervalHours,
  dailyTimes,
  specificDays,
}

class ReminderSchedule {
  final ScheduleType type;
  final int intervalHours; // For intervalHours (1 to 24)
  final TimeOfDay startTime; // Anchor time
  final List<TimeOfDay> dailyTimes; // For dailyTimes
  final List<int> daysOfWeek; // 1 = Mon, 7 = Sun (for specificDays)

  const ReminderSchedule({
    this.type = ScheduleType.intervalHours,
    this.intervalHours = 8,
    this.startTime = const TimeOfDay(hour: 8, minute: 0),
    this.dailyTimes = const [TimeOfDay(hour: 8, minute: 0)],
    this.daysOfWeek = const [1, 2, 3, 4, 5, 6, 7],
  });

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'intervalHours': intervalHours,
        'startHour': startTime.hour,
        'startMinute': startTime.minute,
        'dailyTimes': dailyTimes.map((t) => {'h': t.hour, 'm': t.minute}).toList(),
        'daysOfWeek': daysOfWeek,
      };

  factory ReminderSchedule.fromJson(Map<String, dynamic> json) {
    ScheduleType parsedType = ScheduleType.intervalHours;
    if (json['type'] == 'dailyTimes') parsedType = ScheduleType.dailyTimes;
    if (json['type'] == 'specificDays') parsedType = ScheduleType.specificDays;

    final startH = json['startHour'] as int? ?? 8;
    final startM = json['startMinute'] as int? ?? 0;

    final rawDaily = json['dailyTimes'] as List<dynamic>? ?? [];
    final List<TimeOfDay> parsedDaily = rawDaily.map((item) {
      final map = item as Map<String, dynamic>;
      return TimeOfDay(hour: map['h'] as int? ?? 8, minute: map['m'] as int? ?? 0);
    }).toList();

    final rawDays = json['daysOfWeek'] as List<dynamic>? ?? [1, 2, 3, 4, 5, 6, 7];
    final List<int> parsedDays = rawDays.map((d) => d as int).toList();

    return ReminderSchedule(
      type: parsedType,
      intervalHours: (json['intervalHours'] as int? ?? 8).clamp(1, 24),
      startTime: TimeOfDay(hour: startH, minute: startM),
      dailyTimes: parsedDaily.isNotEmpty ? parsedDaily : [TimeOfDay(hour: startH, minute: startM)],
      daysOfWeek: parsedDays.isNotEmpty ? parsedDays : [1, 2, 3, 4, 5, 6, 7],
    );
  }

  String get summaryText {
    switch (type) {
      case ScheduleType.intervalHours:
        return 'Every $intervalHours hours (starts ${formatTimeOfDay(startTime)})';
      case ScheduleType.dailyTimes:
        return '${dailyTimes.length} times a day (${dailyTimes.map(formatTimeOfDay).join(', ')})';
      case ScheduleType.specificDays:
        final days = daysOfWeek.map(_dayShortName).join(', ');
        return '$days at ${formatTimeOfDay(startTime)}';
    }
  }

  static String formatTimeOfDay(TimeOfDay t) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, t.hour, t.minute);
    return DateFormat('hh:mm a').format(dt);
  }

  static String _dayShortName(int day) {
    switch (day) {
      case 1:
        return 'Mon';
      case 2:
        return 'Tue';
      case 3:
        return 'Wed';
      case 4:
        return 'Thu';
      case 5:
        return 'Fri';
      case 6:
        return 'Sat';
      case 7:
        return 'Sun';
      default:
        return '';
    }
  }
}

class Reminder {
  final String id;
  final MedicineItem medicine;
  final ReminderSchedule schedule;
  final DateTime createdTime;
  final String note;
  bool isActive;
  DateTime nextAlarmTime;
  DateTime? lastTakenTime;

  Reminder({
    required this.id,
    required this.medicine,
    required this.schedule,
    required this.createdTime,
    this.note = '',
    this.isActive = true,
    DateTime? nextAlarmTime,
    this.lastTakenTime,
  }) : nextAlarmTime = nextAlarmTime ?? _computeInitialNextTime(schedule, createdTime);

  static DateTime _computeInitialNextTime(ReminderSchedule sched, DateTime anchor) {
    final now = DateTime.now();

    if (sched.type == ScheduleType.intervalHours) {
      final safeInterval = sched.intervalHours.clamp(1, 24);
      final intervalDuration = Duration(hours: safeInterval);

      // Start today at startTime
      var candidate = DateTime(
        now.year,
        now.month,
        now.day,
        sched.startTime.hour,
        sched.startTime.minute,
      );

      // If candidate is in the past, jump ahead using division (O(1), zero infinite loop risk!)
      if (candidate.isBefore(now)) {
        final diffMs = now.difference(candidate).inMilliseconds;
        final steps = (diffMs / intervalDuration.inMilliseconds).ceil();
        candidate = candidate.add(intervalDuration * steps);
      }
      return candidate;
    } else if (sched.type == ScheduleType.dailyTimes) {
      DateTime? closest;
      for (final t in sched.dailyTimes) {
        var c = DateTime(now.year, now.month, now.day, t.hour, t.minute);
        if (c.isBefore(now)) {
          c = c.add(const Duration(days: 1));
        }
        if (closest == null || c.isBefore(closest)) {
          closest = c;
        }
      }
      return closest ?? now.add(const Duration(hours: 1));
    } else {
      // Specific days
      for (int dayOffset = 0; dayOffset < 7; dayOffset++) {
        final targetDate = now.add(Duration(days: dayOffset));
        if (sched.daysOfWeek.contains(targetDate.weekday)) {
          final candidate = DateTime(
            targetDate.year,
            targetDate.month,
            targetDate.day,
            sched.startTime.hour,
            sched.startTime.minute,
          );
          if (candidate.isAfter(now)) {
            return candidate;
          }
        }
      }
      return now.add(const Duration(days: 1));
    }
  }

  void recalculateNextAlarm() {
    final now = DateTime.now();

    if (schedule.type == ScheduleType.intervalHours) {
      final safeInterval = schedule.intervalHours.clamp(1, 24);
      final intervalDuration = Duration(hours: safeInterval);

      var candidate = nextAlarmTime;
      if (candidate.isBefore(now)) {
        final diffMs = now.difference(candidate).inMilliseconds;
        final steps = (diffMs / intervalDuration.inMilliseconds).ceil();
        candidate = candidate.add(intervalDuration * (steps > 0 ? steps : 1));
      } else {
        candidate = candidate.add(intervalDuration);
      }
      nextAlarmTime = candidate;
    } else if (schedule.type == ScheduleType.dailyTimes) {
      DateTime? closest;
      for (final t in schedule.dailyTimes) {
        var c = DateTime(now.year, now.month, now.day, t.hour, t.minute);
        if (!c.isAfter(now)) {
          c = c.add(const Duration(days: 1));
        }
        if (closest == null || c.isBefore(closest)) {
          closest = c;
        }
      }
      nextAlarmTime = closest ?? now.add(const Duration(hours: 4));
    } else {
      // Specific days
      for (int dayOffset = 1; dayOffset <= 7; dayOffset++) {
        final targetDate = now.add(Duration(days: dayOffset));
        if (schedule.daysOfWeek.contains(targetDate.weekday)) {
          final candidate = DateTime(
            targetDate.year,
            targetDate.month,
            targetDate.day,
            schedule.startTime.hour,
            schedule.startTime.minute,
          );
          nextAlarmTime = candidate;
          return;
        }
      }
      nextAlarmTime = now.add(const Duration(days: 1));
    }
  }

  String get countdownString {
    if (!isActive) return 'Paused';

    final now = DateTime.now();
    final diff = nextAlarmTime.difference(now);

    if (diff.isNegative) {
      final pastMins = diff.inMinutes.abs();
      if (pastMins < 60) {
        return 'Due now ($pastMins mins ago)';
      } else {
        return 'Overdue by ${(pastMins / 60).floor()} hrs';
      }
    }

    final hours = diff.inHours;
    final mins = diff.inMinutes % 60;

    if (hours == 0) {
      return 'In $mins min${mins == 1 ? '' : 's'}';
    } else if (hours < 24) {
      return 'In $hours hr${hours == 1 ? '' : 's'} $mins min${mins == 1 ? '' : 's'}';
    } else {
      final days = (hours / 24).floor();
      return 'In $days day${days == 1 ? '' : 's'}';
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'medicine': medicine.toJson(),
        'schedule': schedule.toJson(),
        'createdTime': createdTime.toIso8601String(),
        'note': note,
        'isActive': isActive,
        'nextAlarmTime': nextAlarmTime.toIso8601String(),
        'lastTakenTime': lastTakenTime?.toIso8601String(),
      };

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'] as String,
      medicine: MedicineItem.fromJson(json['medicine'] as Map<String, dynamic>),
      schedule: ReminderSchedule.fromJson(json['schedule'] as Map<String, dynamic>),
      createdTime: DateTime.parse(json['createdTime'] as String),
      note: json['note'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
      nextAlarmTime: DateTime.parse(json['nextAlarmTime'] as String),
      lastTakenTime: json['lastTakenTime'] != null ? DateTime.parse(json['lastTakenTime'] as String) : null,
    );
  }
}
