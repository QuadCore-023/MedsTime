import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/dose_log.dart';
import '../models/reminder.dart';
import '../models/visit_reminder.dart';
import '../services/meds_storage.dart';
import 'add_edit_reminder_screen.dart';

class RemindersScreen extends StatefulWidget {
  final MedsStorage storage;
  final VoidCallback? onOpenDrawer;

  const RemindersScreen({
    super.key,
    required this.storage,
    this.onOpenDrawer,
  });

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  String _filter = 'All'; // 'All', 'Medicines', 'Visits'
  String _query = '';
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _showAddChooser() async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141D26),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(height: 16),
            const Text('Add Reminder', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              tileColor: const Color(0xFF1B2836),
              leading: const CircleAvatar(
                backgroundColor: Color(0x2200BFA5),
                child: Icon(Icons.medication_rounded, color: Colors.tealAccent),
              ),
              title: const Text('Medicine Reminder', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: const Text('Interval hours, daily times, or specific days', style: TextStyle(color: Colors.white54, fontSize: 12)),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AddEditReminderScreen(storage: widget.storage)),
                );
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              tileColor: const Color(0xFF1B2836),
              leading: const CircleAvatar(
                backgroundColor: Color(0x2238BDF8),
                child: Icon(Icons.local_hospital_rounded, color: Color(0xFF38BDF8)),
              ),
              title: const Text('Hospital / Clinic Visit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: const Text('Doctor appointment, checkup, lab, or booster visit', style: TextStyle(color: Colors.white54, fontSize: 12)),
              onTap: () {
                Navigator.pop(ctx);
                _openVisitSheet();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openVisitSheet({VisitReminder? editing}) async {
    final titleCtrl = TextEditingController(text: editing?.title ?? '');
    final facilityCtrl = TextEditingController(text: editing?.facility ?? '');
    final doctorCtrl = TextEditingController(text: editing?.doctor ?? '');
    final notesCtrl = TextEditingController(text: editing?.notes ?? '');

    DateTime selectedDate = editing?.visitDateTime ?? DateTime.now().add(const Duration(days: 1));
    TimeOfDay selectedTime = editing != null
        ? TimeOfDay.fromDateTime(editing.visitDateTime)
        : const TimeOfDay(hour: 9, minute: 0);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF141D26),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    editing == null ? 'Add Hospital / Clinic Visit' : 'Edit Visit Reminder',
                    style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  _field(titleCtrl, 'Appointment Name (e.g. Follow-up Checkup, 2nd Booster)'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () async {
                            final d = await showDatePicker(
                              context: ctx,
                              initialDate: selectedDate,
                              firstDate: DateTime.now().subtract(const Duration(days: 1)),
                              lastDate: DateTime.now().add(const Duration(days: 3650)),
                            );
                            if (d != null) setModalState(() => selectedDate = d);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1C2836),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today, color: Color(0xFF38BDF8), size: 17),
                                const SizedBox(width: 8),
                                Text(DateFormat('MMM dd, yyyy').format(selectedDate),
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () async {
                            final t = await showTimePicker(context: ctx, initialTime: selectedTime);
                            if (t != null) setModalState(() => selectedTime = t);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1C2836),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.schedule, color: Color(0xFF38BDF8), size: 17),
                                const SizedBox(width: 8),
                                Text(selectedTime.format(ctx),
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _field(facilityCtrl, 'Hospital / Clinic Name (Optional)'),
                  const SizedBox(height: 10),
                  _field(doctorCtrl, 'Doctor in Charge (Optional)'),
                  const SizedBox(height: 10),
                  _field(notesCtrl, 'Notes / Preparation (e.g. Fasting required)', maxLines: 2),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF38BDF8),
                        foregroundColor: const Color(0xFF0A1929),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () async {
                        final title = titleCtrl.text.trim();
                        if (title.isEmpty) return;
                        final dt = DateTime(
                          selectedDate.year,
                          selectedDate.month,
                          selectedDate.day,
                          selectedTime.hour,
                          selectedTime.minute,
                        );
                        final visit = VisitReminder(
                          id: editing?.id ?? 'visit-${DateTime.now().millisecondsSinceEpoch}',
                          title: title,
                          visitDateTime: dt,
                          facility: facilityCtrl.text.trim(),
                          doctor: doctorCtrl.text.trim(),
                          notes: notesCtrl.text.trim(),
                          isCompleted: editing?.isCompleted ?? false,
                          isActive: true,
                        );
                        await widget.storage.addOrUpdateVisit(visit);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: Text(
                        editing == null ? 'Save Visit Reminder' : 'Update Visit Reminder',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmCompleteVisit(VisitReminder visit) async {
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16212D),
        title: const Text('Complete Visit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(
          'Mark "${visit.title}" as completed and save it to your Medical Records?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, 'cancel'), child: const Text('Cancel', style: TextStyle(color: Colors.white54))),
          TextButton(onPressed: () => Navigator.pop(ctx, 'only'), child: const Text('Done Only', style: TextStyle(color: Colors.white70))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.tealAccent, foregroundColor: const Color(0xFF00382E)),
            onPressed: () => Navigator.pop(ctx, 'save'),
            child: const Text('Done & Save Record'),
          ),
        ],
      ),
    );
    if (choice == 'save') {
      await widget.storage.completeVisit(visit, logToMedicalRecords: true);
    } else if (choice == 'only') {
      await widget.storage.completeVisit(visit, logToMedicalRecords: false);
    }
  }

  Widget _field(TextEditingController ctrl, String label, {int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54, fontSize: 13),
        filled: true,
        fillColor: const Color(0xFF1C2836),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();

    final meds = (_filter == 'All' || _filter == 'Medicines')
        ? widget.storage.reminders.where((r) {
            if (q.isEmpty) return true;
            return r.medicine.name.toLowerCase().contains(q) || r.note.toLowerCase().contains(q);
          }).toList()
        : <Reminder>[];
    meds.sort((a, b) => a.nextAlarmTime.compareTo(b.nextAlarmTime));

    final visits = (_filter == 'All' || _filter == 'Visits')
        ? widget.storage.visitReminders.where((v) {
            if (q.isEmpty) return true;
            return v.title.toLowerCase().contains(q) ||
                v.facility.toLowerCase().contains(q) ||
                v.doctor.toLowerCase().contains(q);
          }).toList()
        : <VisitReminder>[];

    return Scaffold(
      backgroundColor: const Color(0xFF0F151C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF141D26),
        leading: widget.onOpenDrawer != null
            ? IconButton(icon: const Icon(Icons.menu), onPressed: widget.onOpenDrawer)
            : null,
        title: const Text('Reminders', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.tealAccent,
        foregroundColor: const Color(0xFF00382E),
        onPressed: _showAddChooser,
        icon: const Icon(Icons.add),
        label: const Text('Add Reminder', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: TextField(
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Filter medicines or hospital visits...',
                hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                prefixIcon: const Icon(Icons.search, color: Colors.tealAccent, size: 20),
                filled: true,
                fillColor: const Color(0xFF16212D),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: ['All', 'Medicines', 'Visits'].map((f) {
                final sel = _filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      f == 'Visits' ? 'Hospital Visits' : f,
                      style: TextStyle(
                        color: sel ? const Color(0xFF00382E) : Colors.white70,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    selected: sel,
                    selectedColor: Colors.tealAccent,
                    backgroundColor: const Color(0xFF16212D),
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: (meds.isEmpty && visits.isEmpty)
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.alarm_off_rounded, size: 54, color: Colors.white24),
                          SizedBox(height: 12),
                          Text('No Reminders Yet', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                          SizedBox(height: 6),
                          Text(
                            'Tap "Add Reminder" to schedule daily medicines or upcoming hospital / doctor visits.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white54, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                    children: [
                      if (visits.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Text(
                            'HOSPITAL & CLINIC VISITS',
                            style: TextStyle(color: Color(0xFF38BDF8), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                          ),
                        ),
                        ...visits.map(_buildVisitCard),
                        const SizedBox(height: 12),
                      ],
                      if (meds.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Text(
                            'MEDICINE REMINDERS',
                            style: TextStyle(color: Colors.tealAccent, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                          ),
                        ),
                        ...meds.map(_buildMedCard),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisitCard(VisitReminder visit) {
    final badgeColor = visit.isCompleted
        ? const Color(0xFF34C759)
        : visit.isPastDue
            ? const Color(0xFFEF4444)
            : const Color(0xFF38BDF8);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF16212D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: badgeColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: badgeColor.withValues(alpha: 0.16),
                child: Icon(Icons.local_hospital_rounded, color: badgeColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      visit.title,
                      style: TextStyle(
                        color: visit.isCompleted ? Colors.white54 : Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        decoration: visit.isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    Text(visit.formattedDateTime, style: const TextStyle(color: Colors.white60, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(visit.countdownLabel, style: TextStyle(color: badgeColor, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          if (visit.facility.isNotEmpty || visit.doctor.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              [if (visit.facility.isNotEmpty) visit.facility, if (visit.doctor.isNotEmpty) 'Dr. ${visit.doctor}'].join(' • '),
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
          if (visit.notes.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(visit.notes, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ],
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (!visit.isCompleted)
                TextButton.icon(
                  onPressed: () => _confirmCompleteVisit(visit),
                  icon: const Icon(Icons.check_circle_outline, size: 16, color: Colors.tealAccent),
                  label: const Text('Mark Done', style: TextStyle(color: Colors.tealAccent, fontSize: 12)),
                ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18, color: Colors.white54),
                onPressed: () => _openVisitSheet(editing: visit),
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18, color: Colors.white38),
                onPressed: () => widget.storage.deleteVisit(visit.id),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMedCard(Reminder r) {
    final nextStr = DateFormat('hh:mm a').format(r.nextAlarmTime);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF16212D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: r.isActive ? r.medicine.color.withValues(alpha: 0.4) : Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: r.medicine.color.withValues(alpha: 0.18),
                child: Icon(Icons.medication_rounded, color: r.medicine.color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${r.medicine.name} (${r.medicine.dosage})',
                      style: TextStyle(
                        color: r.isActive ? Colors.white : Colors.white54,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Next: $nextStr • ${r.schedule.summaryText}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white54, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Switch(
                value: r.isActive,
                activeThumbColor: Colors.tealAccent,
                onChanged: (v) => widget.storage.toggleReminder(r.id, v),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (r.isActive)
                TextButton.icon(
                  onPressed: () => widget.storage.logDose(r, DoseAction.taken),
                  icon: const Icon(Icons.check_circle_outline, size: 16, color: Colors.tealAccent),
                  label: const Text('Take Now', style: TextStyle(color: Colors.tealAccent, fontSize: 12)),
                ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18, color: Colors.white54),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AddEditReminderScreen(storage: widget.storage, existingReminder: r)),
                  );
                },
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18, color: Colors.white38),
                onPressed: () => widget.storage.deleteReminder(r.id),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
