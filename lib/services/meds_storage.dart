import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/medicine.dart';
import '../models/reminder.dart';
import '../models/dose_log.dart';

class MedsStorage extends ChangeNotifier {
  static const String _keyReminders = 'medstime_reminders_v2';
  static const String _keyLibrary = 'medstime_library_v2';
  static const String _keyLogs = 'medstime_logs_v2';
  static const String _keySound = 'medstime_setting_sound';
  static const String _keyVibrate = 'medstime_setting_vibrate';
  static const String _keyRingtone = 'medstime_setting_ringtone';

  final List<Reminder> reminders = [];
  final List<MedicineItem> library = [];
  final List<DoseLog> logs = [];

  bool isSoundEnabled = true;
  bool isVibrationEnabled = true;
  String selectedRingtone = 'Medical Chime';

  bool isLoaded = false;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    // Load Settings
    isSoundEnabled = prefs.getBool(_keySound) ?? true;
    isVibrationEnabled = prefs.getBool(_keyVibrate) ?? true;
    selectedRingtone = prefs.getString(_keyRingtone) ?? 'Medical Chime';

    // Load Medicine Library
    library.clear();
    final rawLib = prefs.getString(_keyLibrary);
    if (rawLib != null) {
      try {
        final List<dynamic> list = jsonDecode(rawLib);
        library.addAll(list.map((x) => MedicineItem.fromJson(x as Map<String, dynamic>)));
      } catch (e) {
        debugPrint('Error loading library: $e');
      }
    }
    if (library.isEmpty) {
      library.addAll(MedicineItem.defaultLibrary);
    }

    // Load Reminders
    reminders.clear();
    final rawReminders = prefs.getString(_keyReminders);
    if (rawReminders != null) {
      try {
        final List<dynamic> list = jsonDecode(rawReminders);
        reminders.addAll(list.map((x) => Reminder.fromJson(x as Map<String, dynamic>)));
      } catch (e) {
        debugPrint('Error loading reminders: $e');
      }
    }

    // If initial run with no reminders, add 2 helpful default reminders
    if (reminders.isEmpty && rawReminders == null) {
      final now = DateTime.now();
      reminders.add(Reminder(
        id: 'rem-demo-paracetamol',
        medicine: MedicineItem.defaultLibrary[0], // Paracetamol
        schedule: const ReminderSchedule(
          type: ScheduleType.intervalHours,
          intervalHours: 8,
        ),
        createdTime: now,
        note: 'Take with warm water after eating.',
        isActive: true,
      ));
      reminders.add(Reminder(
        id: 'rem-demo-vitaminc',
        medicine: MedicineItem.defaultLibrary[6], // Vitamin C
        schedule: const ReminderSchedule(
          type: ScheduleType.dailyTimes,
          intervalHours: 24,
        ),
        createdTime: now,
        note: 'Daily immune booster in the morning.',
        isActive: true,
      ));
      await _saveReminders();
    }

    // Load Dose Logs
    logs.clear();
    final rawLogs = prefs.getString(_keyLogs);
    if (rawLogs != null) {
      try {
        final List<dynamic> list = jsonDecode(rawLogs);
        logs.addAll(list.map((x) => DoseLog.fromJson(x as Map<String, dynamic>)));
      } catch (e) {
        debugPrint('Error loading logs: $e');
      }
    }

    isLoaded = true;
    notifyListeners();
  }

  Future<void> _saveReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final str = jsonEncode(reminders.map((r) => r.toJson()).toList());
    await prefs.setString(_keyReminders, str);
  }

  Future<void> _saveLibrary() async {
    final prefs = await SharedPreferences.getInstance();
    final str = jsonEncode(library.map((m) => m.toJson()).toList());
    await prefs.setString(_keyLibrary, str);
  }

  Future<void> _saveLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final str = jsonEncode(logs.map((l) => l.toJson()).toList());
    await prefs.setString(_keyLogs, str);
  }

  Future<void> addOrUpdateReminder(Reminder reminder) async {
    final idx = reminders.indexWhere((r) => r.id == reminder.id);
    if (idx >= 0) {
      reminders[idx] = reminder;
    } else {
      reminders.add(reminder);
    }
    await _saveReminders();
    notifyListeners();
  }

  Future<void> deleteReminder(String id) async {
    reminders.removeWhere((r) => r.id == id);
    await _saveReminders();
    notifyListeners();
  }

  Future<void> toggleReminder(String id, bool active) async {
    final r = reminders.firstWhere((x) => x.id == id);
    r.isActive = active;
    if (active && r.nextAlarmTime.isBefore(DateTime.now())) {
      r.recalculateNextAlarm();
    }
    await _saveReminders();
    notifyListeners();
  }

  Future<void> addMedicineToLibrary(MedicineItem item) async {
    library.add(item);
    await _saveLibrary();
    notifyListeners();
  }

  Future<void> logDose(Reminder reminder, DoseAction action, {String note = ''}) async {
    final log = DoseLog(
      id: 'log-${DateTime.now().millisecondsSinceEpoch}',
      reminderId: reminder.id,
      medicineName: reminder.medicine.name,
      dosage: reminder.medicine.dosage,
      action: action,
      timestamp: DateTime.now(),
      note: note,
    );
    logs.insert(0, log);
    await _saveLogs();

    if (action == DoseAction.taken) {
      reminder.lastTakenTime = DateTime.now();
      reminder.recalculateNextAlarm();
      await _saveReminders();
    }

    notifyListeners();
  }

  Future<void> snoozeReminder(String id, int minutes) async {
    final r = reminders.firstWhere((x) => x.id == id);
    r.nextAlarmTime = DateTime.now().add(Duration(minutes: minutes));
    await logDose(r, DoseAction.snoozed, note: 'Snoozed for $minutes mins');
    await _saveReminders();
    notifyListeners();
  }

  Future<void> updateSettings({
    bool? sound,
    bool? vibrate,
    String? ringtone,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (sound != null) {
      isSoundEnabled = sound;
      await prefs.setBool(_keySound, sound);
    }
    if (vibrate != null) {
      isVibrationEnabled = vibrate;
      await prefs.setBool(_keyVibrate, vibrate);
    }
    if (ringtone != null) {
      selectedRingtone = ringtone;
      await prefs.setString(_keyRingtone, ringtone);
    }
    notifyListeners();
  }

  // Today's Adherence Rate (e.g. 75%)
  double get todayAdherenceRate {
    final now = DateTime.now();
    final todayLogs = logs.where((l) =>
        l.timestamp.year == now.year &&
        l.timestamp.month == now.month &&
        l.timestamp.day == now.day &&
        (l.action == DoseAction.taken || l.action == DoseAction.skipped)).toList();

    if (todayLogs.isEmpty) return 1.0;
    final taken = todayLogs.where((l) => l.action == DoseAction.taken).length;
    return taken / todayLogs.length;
  }
}
