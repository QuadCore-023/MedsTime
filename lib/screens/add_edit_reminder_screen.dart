import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/medicine.dart';
import '../models/reminder.dart';
import '../services/meds_storage.dart';

class AddEditReminderScreen extends StatefulWidget {
  final MedsStorage storage;
  final Reminder? existingReminder;
  final MedicineItem? initialMedicine;

  const AddEditReminderScreen({
    super.key,
    required this.storage,
    this.existingReminder,
    this.initialMedicine,
  });

  @override
  State<AddEditReminderScreen> createState() => _AddEditReminderScreenState();
}

class _AddEditReminderScreenState extends State<AddEditReminderScreen> {
  late TextEditingController _nameController;
  late TextEditingController _dosageController;
  late TextEditingController _noteController;

  late ScheduleType _scheduleType;
  late int _intervalHours;
  late TimeOfDay _startTime;
  late List<TimeOfDay> _dailyTimes;
  late List<int> _daysOfWeek;

  int _selectedColorValue = 0xFF00897B;

  @override
  void initState() {
    super.initState();

    final r = widget.existingReminder;
    final m = widget.initialMedicine ?? r?.medicine;

    _nameController = TextEditingController(text: m?.name ?? '');
    _dosageController = TextEditingController(text: m?.dosage ?? '1 tablet');
    _noteController = TextEditingController(text: r?.note ?? '');

    _selectedColorValue = m?.colorValue ?? 0xFF00897B;

    if (r != null) {
      _scheduleType = r.schedule.type;
      _intervalHours = r.schedule.intervalHours;
      _startTime = r.schedule.startTime;
      _dailyTimes = List.from(r.schedule.dailyTimes);
      _daysOfWeek = List.from(r.schedule.daysOfWeek);
    } else {
      _scheduleType = ScheduleType.intervalHours;
      _intervalHours = 8;
      _startTime = const TimeOfDay(hour: 8, minute: 0);
      _dailyTimes = [const TimeOfDay(hour: 8, minute: 0), const TimeOfDay(hour: 20, minute: 0)];
      _daysOfWeek = [1, 2, 3, 4, 5, 6, 7];
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
    );
    if (picked != null) {
      setState(() => _startTime = picked);
    }
  }

  Future<void> _addDailyTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 12, minute: 0),
    );
    if (picked != null) {
      setState(() {
        _dailyTimes.add(picked);
        _dailyTimes.sort((a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));
      });
    }
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a medicine name')),
      );
      return;
    }

    final medItem = MedicineItem(
      id: widget.existingReminder?.medicine.id ?? 'med-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      dosage: _dosageController.text.trim().isEmpty ? '1 dose' : _dosageController.text.trim(),
      colorValue: _selectedColorValue,
      description: widget.initialMedicine?.description ?? '',
      category: widget.initialMedicine?.category ?? 'General',
    );

    final schedule = ReminderSchedule(
      type: _scheduleType,
      intervalHours: _intervalHours,
      startTime: _startTime,
      dailyTimes: _dailyTimes.isNotEmpty ? _dailyTimes : [_startTime],
      daysOfWeek: _daysOfWeek.isNotEmpty ? _daysOfWeek : [1, 2, 3, 4, 5, 6, 7],
    );

    final reminder = Reminder(
      id: widget.existingReminder?.id ?? 'rem-${DateTime.now().millisecondsSinceEpoch}',
      medicine: medItem,
      schedule: schedule,
      createdTime: widget.existingReminder?.createdTime ?? DateTime.now(),
      note: _noteController.text.trim(),
      isActive: widget.existingReminder?.isActive ?? true,
    );

    widget.storage.addOrUpdateReminder(reminder);
    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.existingReminder != null ? 'Alarm updated!' : 'New medication alarm saved!'),
        backgroundColor: Colors.teal,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _delete() {
    if (widget.existingReminder == null) return;
    widget.storage.deleteReminder(widget.existingReminder!.id);
    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Reminder deleted.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingReminder != null;

    final colorOptions = [
      0xFF00897B, // Teal
      0xFFE53935, // Red
      0xFFFB8C00, // Orange
      0xFF1E88E5, // Blue
      0xFF8E24AA, // Purple
      0xFF43A047, // Green
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0F151C),
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Reminder' : 'Set New Reminder', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF141D26),
        elevation: 0,
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: _delete,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Medicine Card Header Input
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF16212D),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    decoration: const InputDecoration(
                      labelText: 'Medicine Name *',
                      labelStyle: TextStyle(color: Colors.tealAccent),
                      hintText: 'e.g. Paracetamol',
                      hintStyle: TextStyle(color: Colors.white38),
                      prefixIcon: Icon(Icons.medication, color: Colors.tealAccent),
                      border: InputBorder.none,
                    ),
                  ),
                  const Divider(color: Colors.white12),
                  TextField(
                    controller: _dosageController,
                    style: const TextStyle(color: Colors.white70, fontSize: 15),
                    decoration: const InputDecoration(
                      labelText: 'Dosage / Strength',
                      labelStyle: TextStyle(color: Colors.white54),
                      hintText: 'e.g. 500 mg, 2 capsules',
                      hintStyle: TextStyle(color: Colors.white38),
                      prefixIcon: Icon(Icons.fitness_center, color: Colors.white54),
                      border: InputBorder.none,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Color Picker Chips
            const Text('Card Accent Color', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 8),
            Row(
              children: colorOptions.map((cVal) {
                final isSel = _selectedColorValue == cVal;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColorValue = cVal),
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Color(cVal),
                      shape: BoxShape.circle,
                      border: isSel ? Border.all(color: Colors.white, width: 3) : null,
                    ),
                    child: isSel ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // Schedule Mode Selection
            const Text('Frequency / Schedule Type', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildScheduleTypeTab('Every X Hours', ScheduleType.intervalHours),
                const SizedBox(width: 8),
                _buildScheduleTypeTab('Daily Times', ScheduleType.dailyTimes),
                const SizedBox(width: 8),
                _buildScheduleTypeTab('Specific Days', ScheduleType.specificDays),
              ],
            ),

            const SizedBox(height: 16),

            // Schedule Config Container
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF16212D),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.tealAccent.withValues(alpha: 0.3)),
              ),
              child: _buildScheduleOptions(),
            ),

            const SizedBox(height: 24),

            // Notes & Food Instructions
            const Text('Notes & Instructions', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              style: const TextStyle(color: Colors.white),
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'e.g. Take with meals, drink plenty of water...',
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: const Color(0xFF16212D),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Colors.white12)),
              ),
            ),
            const SizedBox(height: 8),
            // Quick Note Suggestion Chips
            Wrap(
              spacing: 6,
              children: [
                _buildQuickTag('With food'),
                _buildQuickTag('Before meal'),
                _buildQuickTag('Before sleep'),
                _buildQuickTag('Drink full glass of water'),
              ],
            ),

            const SizedBox(height: 36),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.tealAccent,
                  foregroundColor: const Color(0xFF00382E),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                  elevation: 2,
                ),
                onPressed: _save,
                icon: const Icon(Icons.check_circle_outline, size: 24),
                label: Text(
                  isEditing ? 'UPDATE REMINDER' : 'SAVE REMINDER',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 1.0),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleTypeTab(String label, ScheduleType type) {
    final isSel = _scheduleType == type;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _scheduleType = type),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSel ? Colors.tealAccent.withValues(alpha: 0.2) : const Color(0xFF1A2633),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: isSel ? Colors.tealAccent : Colors.transparent),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSel ? Colors.tealAccent : Colors.white70,
              fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScheduleOptions() {
    switch (_scheduleType) {
      case ScheduleType.intervalHours:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('Repeat Interval: ', style: TextStyle(color: Colors.white70, fontSize: 13)),
                Text(
                  'Every $_intervalHours hours',
                  style: const TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ],
            ),
            Slider(
              value: _intervalHours.toDouble(),
              min: 1,
              max: 24,
              divisions: 23,
              activeColor: Colors.tealAccent,
              inactiveColor: Colors.white12,
              onChanged: (val) => setState(() => _intervalHours = val.toInt()),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('First dose time today:', style: TextStyle(color: Colors.white70, fontSize: 13)),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white10,
                    foregroundColor: Colors.tealAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: _pickStartTime,
                  icon: const Icon(Icons.access_time, size: 18),
                  label: Text(_formatTime(_startTime), style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        );

      case ScheduleType.dailyTimes:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Dose Times throughout the day:', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ..._dailyTimes.map((t) => Chip(
                      backgroundColor: const Color(0xFF1E2E3E),
                      label: Text(_formatTime(t), style: const TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold)),
                      deleteIcon: const Icon(Icons.close, size: 16, color: Colors.white54),
                      onDeleted: _dailyTimes.length > 1
                          ? () => setState(() => _dailyTimes.remove(t))
                          : null,
                    )),
                ActionChip(
                  avatar: const Icon(Icons.add, color: Colors.tealAccent, size: 18),
                  label: const Text('Add Time', style: TextStyle(color: Colors.tealAccent)),
                  backgroundColor: Colors.tealAccent.withValues(alpha: 0.15),
                  onPressed: _addDailyTime,
                ),
              ],
            ),
          ],
        );

      case ScheduleType.specificDays:
        final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Active Days:', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (i) {
                final dayNum = i + 1;
                final isSelected = _daysOfWeek.contains(dayNum);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        if (_daysOfWeek.length > 1) _daysOfWeek.remove(dayNum);
                      } else {
                        _daysOfWeek.add(dayNum);
                      }
                    });
                  },
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.tealAccent : const Color(0xFF1E2E3E),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      days[i],
                      style: TextStyle(
                        color: isSelected ? const Color(0xFF00382E) : Colors.white70,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Alarm Time on selected days:', style: TextStyle(color: Colors.white70, fontSize: 13)),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white10,
                    foregroundColor: Colors.tealAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: _pickStartTime,
                  icon: const Icon(Icons.access_time, size: 18),
                  label: Text(_formatTime(_startTime), style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        );
    }
  }

  Widget _buildQuickTag(String text) {
    return ActionChip(
      label: Text(text, style: const TextStyle(fontSize: 11, color: Colors.white70)),
      backgroundColor: const Color(0xFF16212D),
      side: const BorderSide(color: Colors.white12),
      onPressed: () {
        if (_noteController.text.isEmpty) {
          _noteController.text = text;
        } else if (!_noteController.text.contains(text)) {
          _noteController.text += ', $text';
        }
      },
    );
  }

  String _formatTime(TimeOfDay t) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, t.hour, t.minute);
    return DateFormat('hh:mm a').format(dt);
  }
}
