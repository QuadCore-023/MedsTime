import 'package:flutter/material.dart';
import '../models/reminder.dart';
import '../services/meds_storage.dart';
import '../services/native_bridge.dart';
import 'alarm_screen.dart';

class SettingsScreen extends StatefulWidget {
  final MedsStorage storage;
  final VoidCallback? onOpenDrawer;

  const SettingsScreen({
    super.key,
    required this.storage,
    this.onOpenDrawer,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with WidgetsBindingObserver {
  final List<String> ringtones = [
    'Medical Chime',
    'Gentle Harp',
    'Morning Alert',
    'Classic Bell',
  ];

  MedsPermissionsStatus _perms = const MedsPermissionsStatus();
  bool get _canDrawOverlays => _perms.overlay;
  bool get _isIgnoringBattery => _perms.battery;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermissions();
    }
  }

  Future<void> _checkPermissions() async {
    final status = await NativeBridge.getPermissionsStatus();
    if (mounted) {
      setState(() => _perms = status);
    }
  }

  @override
  Widget build(BuildContext context) {
    final storage = widget.storage;

    return Scaffold(
      backgroundColor: const Color(0xFF0F151C),
      appBar: AppBar(
        leading: widget.onOpenDrawer != null
            ? IconButton(
                icon: const Icon(Icons.menu),
                onPressed: widget.onOpenDrawer,
              )
            : null,
        title: const Text('Settings & Permissions', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF141D26),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. Reliability & Permissions Section
          _buildSectionHeader('SYSTEM PERMISSIONS & ALARM RELIABILITY'),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF16212D),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              children: [
                _buildPermTile(
                  granted: _perms.notifications,
                  title: 'Notifications',
                  subtitleGranted: 'Active • Medicine alerts can notify in the background',
                  subtitleMissing: 'Tap to enable medicine alarm notifications',
                  onTap: () async {
                    await NativeBridge.requestNotificationPermission();
                    await Future.delayed(const Duration(milliseconds: 500));
                    _checkPermissions();
                  },
                ),
                const Divider(color: Colors.white12, height: 1),
                _buildPermTile(
                  granted: _perms.exactAlarms,
                  title: 'Exact Alarms',
                  subtitleGranted: 'Active • Alarms fire on the exact minute even when closed',
                  subtitleMissing: 'Tap to allow exact alarm scheduling in Android',
                  onTap: () => NativeBridge.requestExactAlarmPermission(),
                ),
                const Divider(color: Colors.white12, height: 1),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _canDrawOverlays ? const Color(0xFF00382E) : const Color(0xFF381F00),
                    child: Icon(
                      _canDrawOverlays ? Icons.check_circle : Icons.warning_amber_rounded,
                      color: _canDrawOverlays ? Colors.tealAccent : Colors.amberAccent,
                    ),
                  ),
                  title: const Text('Display Over Other Apps', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    _canDrawOverlays
                        ? 'Active • Alarm screen can pop up over YouTube, games & other apps'
                        : 'Tap to grant permission so alarms pop up above opened apps',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _canDrawOverlays ? Colors.tealAccent.withValues(alpha: 0.15) : Colors.amberAccent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _canDrawOverlays ? 'ENABLED' : 'FIX NOW',
                      style: TextStyle(
                        color: _canDrawOverlays ? Colors.tealAccent : Colors.amberAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  onTap: () async {
                    await NativeBridge.requestOverlayPermission();
                  },
                ),
                const Divider(color: Colors.white12, height: 1),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _isIgnoringBattery ? const Color(0xFF00382E) : const Color(0xFF381F00),
                    child: Icon(
                      _isIgnoringBattery ? Icons.battery_charging_full : Icons.battery_alert,
                      color: _isIgnoringBattery ? Colors.tealAccent : Colors.amberAccent,
                    ),
                  ),
                  title: const Text('Unrestricted Background Activity', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    _isIgnoringBattery
                        ? 'Active • Android Doze mode will not delay or kill your medication alarms'
                        : 'Tap to disable battery restriction so alarms ring with 100% precision',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _isIgnoringBattery ? Colors.tealAccent.withValues(alpha: 0.15) : Colors.amberAccent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _isIgnoringBattery ? 'UNRESTRICTED' : 'FIX NOW',
                      style: TextStyle(
                        color: _isIgnoringBattery ? Colors.tealAccent : Colors.amberAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  onTap: () async {
                    await NativeBridge.requestIgnoreBatteryOptimizations();
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 2. Alarm & Alert Settings Group
          _buildSectionHeader('ALARM & NOTIFICATION PREFERENCES'),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF16212D),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Sound Alerts', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: const Text('Play alarm ringtone when a medication is due', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  value: storage.isSoundEnabled,
                  activeThumbColor: Colors.tealAccent,
                  onChanged: (val) {
                    storage.updateSettings(sound: val);
                    setState(() {});
                  },
                ),
                const Divider(color: Colors.white12, height: 1),
                SwitchListTile(
                  title: const Text('Vibration', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: const Text('Haptic pulse vibration during alarms', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  value: storage.isVibrationEnabled,
                  activeThumbColor: Colors.tealAccent,
                  onChanged: (val) {
                    storage.updateSettings(vibrate: val);
                    setState(() {});
                  },
                ),
                const Divider(color: Colors.white12, height: 1),
                ListTile(
                  title: const Text('Alarm Tone', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text(storage.selectedRingtone, style: const TextStyle(color: Colors.tealAccent, fontSize: 13)),
                  trailing: const Icon(Icons.chevron_right, color: Colors.white38),
                  onTap: _pickRingtoneDialog,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 3. Test Alarm Button
          _buildSectionHeader('TESTING & SIMULATION'),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF16212D),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white12),
            ),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFF00382E),
                child: Icon(Icons.alarm_on, color: Colors.tealAccent),
              ),
              title: const Text('Trigger Test Alarm Screen', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: const Text('Preview the full-screen interactive medication popup', style: TextStyle(color: Colors.white54, fontSize: 12)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white38),
              onTap: () {
                final demo = storage.reminders.isNotEmpty
                    ? storage.reminders.first
                    : Reminder(
                        id: 'demo-test',
                        medicine: storage.library.first,
                        schedule: const ReminderSchedule(),
                        createdTime: DateTime.now(),
                        note: 'Test dose instructions',
                      );

                Navigator.of(context).push(
                  MaterialPageRoute(
                    fullscreenDialog: true,
                    builder: (_) => AlarmScreen(
                      reminder: demo,
                      storage: storage,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          // 4. About Section
          _buildSectionHeader('ABOUT THE APP & CREDITS'),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF16212D),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.tealAccent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.health_and_safety, color: Colors.tealAccent, size: 28),
                    ),
                    const SizedBox(width: 14),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('MedsTime!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
                        Text('v2.0 • Modern Flutter Edition', style: TextStyle(color: Colors.tealAccent, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'MedsTime is designed to help you manage your medicine reminders efficiently, on time, and with zero confusion.',
                  style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 16),
                const Divider(color: Colors.white12),
                const SizedBox(height: 10),
                const Text('DEVELOPED BY HEXAKILL', style: TextStyle(color: Colors.white38, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.2)),
                const SizedBox(height: 8),
                _buildDeveloperRow('Bas, Domenic', 'Front-End Developer'),
                _buildDeveloperRow('Endriga, Rowell Joshua', 'Lead Developer'),
              ],
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 6, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(color: Colors.white38, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildPermTile({
    required bool granted,
    required String title,
    required String subtitleGranted,
    required String subtitleMissing,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: granted ? const Color(0xFF00382E) : const Color(0xFF381F00),
        child: Icon(
          granted ? Icons.check_circle : Icons.warning_amber_rounded,
          color: granted ? Colors.tealAccent : Colors.amberAccent,
        ),
      ),
      title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      subtitle: Text(
        granted ? subtitleGranted : subtitleMissing,
        style: const TextStyle(color: Colors.white54, fontSize: 12),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: granted ? Colors.tealAccent.withValues(alpha: 0.15) : Colors.amberAccent.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          granted ? 'ENABLED' : 'FIX NOW',
          style: TextStyle(
            color: granted ? Colors.tealAccent : Colors.amberAccent,
            fontWeight: FontWeight.bold,
            fontSize: 10,
          ),
        ),
      ),
      onTap: onTap,
    );
  }

  Widget _buildDeveloperRow(String name, String role) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.person_outline, color: Colors.tealAccent, size: 16),
          const SizedBox(width: 8),
          Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
          const Spacer(),
          Text(role, style: const TextStyle(color: Colors.white54, fontSize: 11)),
        ],
      ),
    );
  }

  void _pickRingtoneDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16212D),
        title: const Text('Select Alarm Tone', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ringtones.map((tone) {
            final isSel = widget.storage.selectedRingtone == tone;
            return ListTile(
              title: Text(tone, style: TextStyle(color: isSel ? Colors.tealAccent : Colors.white, fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
              trailing: isSel ? const Icon(Icons.check, color: Colors.tealAccent) : null,
              onTap: () {
                widget.storage.updateSettings(ringtone: tone);
                Navigator.of(ctx).pop();
                setState(() {});
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}
