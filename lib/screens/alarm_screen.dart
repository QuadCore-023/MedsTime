import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/reminder.dart';
import '../models/dose_log.dart';
import '../services/meds_storage.dart';

class AlarmScreen extends StatefulWidget {
  final Reminder reminder;
  final MedsStorage storage;

  const AlarmScreen({
    super.key,
    required this.reminder,
    required this.storage,
  });

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  Timer? _vibrateTimer;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Continuous gentle haptic vibration if enabled
    if (widget.storage.isVibrationEnabled) {
      _vibrateTimer = Timer.periodic(const Duration(seconds: 2), (_) {
        HapticFeedback.heavyImpact();
      });
      HapticFeedback.heavyImpact();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _vibrateTimer?.cancel();
    super.dispose();
  }

  void _takeMedication() {
    _vibrateTimer?.cancel();
    widget.storage.logDose(widget.reminder, DoseAction.taken);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Dose logged: ${widget.reminder.medicine.name} marked as taken!'),
        backgroundColor: Colors.teal,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _snooze(int minutes) {
    _vibrateTimer?.cancel();
    widget.storage.snoozeReminder(widget.reminder.id, minutes);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Alarm snoozed for $minutes minutes.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _skip() {
    _vibrateTimer?.cancel();
    widget.storage.logDose(widget.reminder, DoseAction.skipped, note: 'User skipped dose');
    widget.reminder.recalculateNextAlarm();
    widget.storage.addOrUpdateReminder(widget.reminder);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final med = widget.reminder.medicine;
    final currentTimeStr = DateFormat('hh:mm a').format(DateTime.now());

    return PopScope(
      canPop: false, // Prevent accidental dismissal by back button
      child: Scaffold(
        backgroundColor: const Color(0xFF0D141C),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                const Spacer(flex: 1),

                // Pulsing Meds Icon
                ScaleTransition(
                  scale: _pulseAnimation,
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: med.color.withValues(alpha: 0.2),
                      border: Border.all(color: med.color, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: med.color.withValues(alpha: 0.4),
                          blurRadius: 30,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.medication,
                      size: 54,
                      color: med.color,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // Digital Clock
                Text(
                  currentTimeStr,
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2.0,
                  ),
                ),

                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.teal.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.tealAccent.withValues(alpha: 0.4)),
                  ),
                  child: const Text(
                    'TIME FOR MEDICATION',
                    style: TextStyle(
                      color: Colors.tealAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Medicine Details Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16212D),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        med.name,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        med.dosage,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: med.color,
                        ),
                      ),
                      if (widget.reminder.note.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        const Divider(color: Colors.white12),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.info_outline, color: Colors.white54, size: 16),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                widget.reminder.note,
                                style: const TextStyle(color: Colors.white70, fontSize: 13),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                const Spacer(flex: 2),

                // Action: Confirm Dose
                SizedBox(
                  width: double.infinity,
                  height: 62,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.tealAccent,
                      foregroundColor: const Color(0xFF00382E),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
                      elevation: 4,
                    ),
                    onPressed: _takeMedication,
                    icon: const Icon(Icons.check_circle, size: 28),
                    label: const Text(
                      'I TOOK THIS MEDICATION',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.8),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // Action: Snooze
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white70,
                          side: const BorderSide(color: Colors.white24),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: () => _snooze(10),
                        icon: const Icon(Icons.snooze, size: 18),
                        label: const Text('+10m Snooze'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white38,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: _skip,
                        child: const Text('Skip Dose'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
