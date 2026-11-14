import 'dart:async';
import 'package:flutter/services.dart';
import '../models/reminder.dart';
import 'meds_storage.dart';

class AlarmService {
  final MedsStorage storage;
  final Function(Reminder reminder) onAlarmTriggered;

  Timer? _ticker;
  final Set<String> _suppressedAlarmIds = {};

  AlarmService({
    required this.storage,
    required this.onAlarmTriggered,
  });

  void start() {
    _ticker?.cancel();
    // Check every 8 seconds
    _ticker = Timer.periodic(const Duration(seconds: 8), (_) => checkAlarms());
    checkAlarms();
  }

  void stop() {
    _ticker?.cancel();
  }

  void checkAlarms() {
    if (!storage.isLoaded) return;

    final now = DateTime.now();

    for (final reminder in storage.reminders) {
      if (!reminder.isActive) continue;

      // Check if due (either right now or within the last 15 minutes and not already shown)
      final diff = now.difference(reminder.nextAlarmTime);

      if (diff.inSeconds >= 0 && diff.inMinutes <= 20) {
        if (!_suppressedAlarmIds.contains(reminder.id)) {
          _suppressedAlarmIds.add(reminder.id);

          // Vibrate if enabled
          if (storage.isVibrationEnabled) {
            HapticFeedback.vibrate();
          }

          onAlarmTriggered(reminder);
          break; // Show one at a time for clarity
        }
      } else if (diff.inSeconds < -5) {
        // Future alarm: reset suppression
        _suppressedAlarmIds.remove(reminder.id);
      }
    }
  }

  void dismissOrSnooze(String reminderId) {
    _suppressedAlarmIds.remove(reminderId);
  }
}
