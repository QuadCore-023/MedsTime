import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/reminder.dart';
import '../models/dose_log.dart';
import '../services/meds_storage.dart';
import 'add_edit_reminder_screen.dart';
import 'medicine_library_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final MedsStorage storage;
  final VoidCallback? onOpenDrawer;

  const HomeScreen({
    super.key,
    required this.storage,
    this.onOpenDrawer,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _filter = 'All'; // 'All', 'Active', 'Due Soon'
  String _searchQuery = '';
  Timer? _countdownTickTimer;

  @override
  void initState() {
    super.initState();
    // Live ticker every 30s to update countdowns smoothly
    _countdownTickTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _countdownTickTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final storage = widget.storage;
    final now = DateTime.now();

    final filteredReminders = storage.reminders.where((r) {
      final matchesSearch = r.medicine.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          r.note.toLowerCase().contains(_searchQuery.toLowerCase());
      if (!matchesSearch) return false;

      if (_filter == 'Active') return r.isActive;
      if (_filter == 'Due Soon') {
        final diff = r.nextAlarmTime.difference(now);
        return r.isActive && diff.inHours <= 3 && !diff.isNegative;
      }
      return true;
    }).toList();

    // Sort by next alarm time
    filteredReminders.sort((a, b) => a.nextAlarmTime.compareTo(b.nextAlarmTime));

    final adherencePercent = (storage.todayAdherenceRate * 100).toInt();

    return Scaffold(
      backgroundColor: const Color(0xFF0F151C),
      appBar: AppBar(
        leading: widget.onOpenDrawer != null
            ? IconButton(
                icon: const Icon(Icons.menu),
                onPressed: widget.onOpenDrawer,
              )
            : null,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.tealAccent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.health_and_safety, color: Colors.tealAccent, size: 22),
            ),
            const SizedBox(width: 10),
            const Text(
              'MedsTime!',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, letterSpacing: 0.5),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF141D26),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white70),
            tooltip: 'Dose History',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => HistoryScreen(storage: storage)),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.local_pharmacy_outlined, color: Colors.white70),
            tooltip: 'Medicine Library',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => MedicineLibraryScreen(storage: storage)),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white70),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => SettingsScreen(storage: storage)),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Adherence Rate Summary Card
          Container(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF004D40).withValues(alpha: 0.8),
                  const Color(0xFF00382E).withValues(alpha: 0.9),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.tealAccent.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TODAY\'S MEDICATION ADHERENCE',
                        style: TextStyle(color: Colors.tealAccent, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$adherencePercent% of doses taken today',
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Stay consistent for optimal health.',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 50,
                      height: 50,
                      child: CircularProgressIndicator(
                        value: storage.todayAdherenceRate,
                        backgroundColor: Colors.white12,
                        valueColor: const AlwaysStoppedAnimation(Colors.tealAccent),
                        strokeWidth: 5,
                      ),
                    ),
                    Text(
                      '$adherencePercent%',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Search & Filter Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 42,
                    child: TextField(
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Filter your reminders...',
                        hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                        prefixIcon: const Icon(Icons.search, size: 18, color: Colors.tealAccent),
                        filled: true,
                        fillColor: const Color(0xFF16212D),
                        contentPadding: EdgeInsets.zero,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      onChanged: (val) => setState(() => _searchQuery = val),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _buildFilterChip('All'),
                const SizedBox(width: 4),
                _buildFilterChip('Active'),
                const SizedBox(width: 4),
                _buildFilterChip('Due Soon'),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Reminders List
          Expanded(
            child: filteredReminders.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.alarm_off, size: 56, color: Colors.white.withValues(alpha: 0.2)),
                        const SizedBox(height: 12),
                        const Text(
                          'No medication reminders found.',
                          style: TextStyle(color: Colors.white60, fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Tap the + button below to add your first reminder!',
                          style: TextStyle(color: Colors.white38, fontSize: 12),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    itemCount: filteredReminders.length,
                    itemBuilder: (context, index) {
                      final reminder = filteredReminders[index];
                      return _buildReminderCard(reminder);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.tealAccent,
        foregroundColor: const Color(0xFF00382E),
        icon: const Icon(Icons.add_alarm),
        label: const Text('Add Reminder', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        onPressed: () => _showAddOptionsSheet(context),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSel = _filter == label;
    return ChoiceChip(
      label: Text(label),
      selected: isSel,
      selectedColor: Colors.tealAccent.withValues(alpha: 0.2),
      backgroundColor: const Color(0xFF16212D),
      labelStyle: TextStyle(
        color: isSel ? Colors.tealAccent : Colors.white60,
        fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
        fontSize: 11,
      ),
      side: BorderSide(color: isSel ? Colors.tealAccent : Colors.white10),
      onSelected: (_) => setState(() => _filter = label),
    );
  }

  Widget _buildReminderCard(Reminder r) {
    final med = r.medicine;
    final nextTimeFormatted = DateFormat('hh:mm a').format(r.nextAlarmTime);

    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AddEditReminderScreen(
              storage: widget.storage,
              existingReminder: r,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF16212D),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: r.isActive ? med.color.withValues(alpha: 0.4) : Colors.white10,
            width: r.isActive ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Icon, Name, Dosage, Switch
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: med.color.withValues(alpha: 0.2),
                  child: Icon(Icons.medication, color: med.color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        med.name,
                        style: TextStyle(
                          color: r.isActive ? Colors.white : Colors.white38,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        med.dosage,
                        style: TextStyle(color: med.color, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: r.isActive,
                  activeThumbColor: Colors.tealAccent,
                  onChanged: (val) {
                    widget.storage.toggleReminder(r.id, val);
                  },
                ),
              ],
            ),

            const SizedBox(height: 10),
            const Divider(color: Colors.white10, height: 1),
            const SizedBox(height: 10),

            // Middle Row: Next Alarm Time & Live Countdown
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.alarm, size: 16, color: Colors.tealAccent),
                    const SizedBox(width: 6),
                    Text(
                      nextTimeFormatted,
                      style: TextStyle(
                        color: r.isActive ? Colors.white : Colors.white38,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: r.isActive ? Colors.tealAccent.withValues(alpha: 0.15) : Colors.white10,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    r.countdownString,
                    style: TextStyle(
                      color: r.isActive ? Colors.tealAccent : Colors.white38,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            // Frequency text
            Text(
              r.schedule.summaryText,
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            ),

            if (r.note.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.notes, size: 14, color: Colors.white38),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      r.note,
                      style: const TextStyle(color: Colors.white70, fontSize: 11, fontStyle: FontStyle.italic),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 10),

            // Bottom Quick Action: "Take Dose Now"
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.tealAccent.withValues(alpha: 0.15),
                  foregroundColor: Colors.tealAccent,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: r.isActive
                    ? () {
                        widget.storage.logDose(r, DoseAction.taken);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Logged: ${med.name} taken! Next dose scheduled.'),
                            backgroundColor: Colors.teal,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    : null,
                icon: const Icon(Icons.check, size: 16),
                label: const Text('Take Now', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddOptionsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF16212D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 16),
              const Text(
                'Add Medication Reminder',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF00382E),
                  child: Icon(Icons.local_pharmacy, color: Colors.tealAccent),
                ),
                title: const Text('Select from Medicine Library', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: const Text('Choose from common prescriptions (Paracetamol, Amoxicillin, etc.)', style: TextStyle(color: Colors.white54, fontSize: 12)),
                trailing: const Icon(Icons.chevron_right, color: Colors.white38),
                onTap: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => MedicineLibraryScreen(storage: widget.storage)),
                  );
                },
              ),
              const Divider(color: Colors.white12),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF1E2E3E),
                  child: Icon(Icons.add, color: Colors.blueAccent),
                ),
                title: const Text('Create Custom Reminder', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: const Text('Type your own medication name, dosage, and schedule', style: TextStyle(color: Colors.white54, fontSize: 12)),
                trailing: const Icon(Icons.chevron_right, color: Colors.white38),
                onTap: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => AddEditReminderScreen(storage: widget.storage)),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
