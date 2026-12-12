import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/medical_record.dart';
import '../services/meds_storage.dart';

class MedicalRecordsScreen extends StatefulWidget {
  final MedsStorage storage;
  final VoidCallback onOpenDrawer;

  const MedicalRecordsScreen({
    super.key,
    required this.storage,
    required this.onOpenDrawer,
  });

  @override
  State<MedicalRecordsScreen> createState() => _MedicalRecordsScreenState();
}

class _MedicalRecordsScreenState extends State<MedicalRecordsScreen> {
  String _filter = 'All';

  Future<void> _openAddOrEditSheet({MedicalRecord? editing}) async {
    final titleCtrl = TextEditingController(text: editing?.title ?? '');
    final facilityCtrl = TextEditingController(text: editing?.facility ?? '');
    final doctorCtrl = TextEditingController(text: editing?.doctor ?? '');
    final notesCtrl = TextEditingController(text: editing?.notes ?? '');

    MedicalRecordCategory category = editing?.category ?? MedicalRecordCategory.vaccineCooldown;
    DateTime selectedDate = editing?.dateTaken ?? DateTime.now();
    bool hasDuration = editing != null ? editing.hasDuration : true;
    bool strictCooldown = editing?.strictCooldown ?? true;

    int durationValue = 5;
    String durationUnit = 'Years';
    if (editing != null && editing.durationDays > 0) {
      if (editing.durationDays % 365 == 0) {
        durationValue = editing.durationDays ~/ 365;
        durationUnit = 'Years';
      } else if (editing.durationDays % 30 == 0) {
        durationValue = editing.durationDays ~/ 30;
        durationUnit = 'Months';
      } else {
        durationValue = editing.durationDays;
        durationUnit = 'Days';
      }
    }
    final durCtrl = TextEditingController(text: durationValue.toString());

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
                    editing == null ? 'Add Medical Record' : 'Edit Medical Record',
                    style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold),
                  ),

                  // Quick Presets (for Vaccines / Cooldowns)
                  if (editing == null) ...[
                    const SizedBox(height: 10),
                    const Text('Quick Presets', style: TextStyle(color: Colors.white54, fontSize: 12)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: MedicalRecord.quickPresets.map((preset) {
                        return ActionChip(
                          backgroundColor: const Color(0xFF1E2D3D),
                          side: const BorderSide(color: Colors.white12),
                          label: Text(preset.title, style: const TextStyle(color: Colors.tealAccent, fontSize: 11)),
                          onPressed: () {
                            setModalState(() {
                              titleCtrl.text = preset.title;
                              category = MedicalRecordCategory.vaccineCooldown;
                              hasDuration = preset.durationDays > 0;
                              strictCooldown = preset.strictCooldown;
                              notesCtrl.text = preset.defaultNotes;
                              if (preset.durationDays % 365 == 0) {
                                durCtrl.text = (preset.durationDays ~/ 365).toString();
                                durationUnit = 'Years';
                              } else if (preset.durationDays % 30 == 0) {
                                durCtrl.text = (preset.durationDays ~/ 30).toString();
                                durationUnit = 'Months';
                              } else {
                                durCtrl.text = preset.durationDays.toString();
                                durationUnit = 'Days';
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],

                  const SizedBox(height: 14),
                  // Category Selector
                  Wrap(
                    spacing: 8,
                    children: [
                      _catChip('Vaccine / Cooldown', MedicalRecordCategory.vaccineCooldown, category, (c) {
                        setModalState(() {
                          category = c;
                          hasDuration = true;
                        });
                      }),
                      _catChip('Surgery / Visit', MedicalRecordCategory.surgeryVisit, category, (c) {
                        setModalState(() {
                          category = c;
                          hasDuration = false;
                        });
                      }),
                      _catChip('Checkup / Other', MedicalRecordCategory.checkupOther, category, (c) {
                        setModalState(() {
                          category = c;
                          hasDuration = false;
                        });
                      }),
                    ],
                  ),

                  const SizedBox(height: 12),
                  _sheetField(titleCtrl, 'Record Name (e.g. Anti-Tetanus, Appendectomy)'),
                  const SizedBox(height: 10),

                  // Date Taken Picker
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: selectedDate,
                        firstDate: DateTime(1950),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setModalState(() => selectedDate = picked);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1C2836),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, color: Colors.tealAccent, size: 18),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text('Date Taken / Event Date', style: TextStyle(color: Colors.white70, fontSize: 13)),
                          ),
                          Text(
                            DateFormat('MMM dd, yyyy').format(selectedDate),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: Colors.tealAccent,
                    title: const Text('Track Effect / Cooldown Duration', style: TextStyle(color: Colors.white, fontSize: 13)),
                    subtitle: const Text('Shows expiry date & protection countdown', style: TextStyle(color: Colors.white54, fontSize: 11)),
                    value: hasDuration,
                    onChanged: (v) => setModalState(() => hasDuration = v),
                  ),

                  if (hasDuration) ...[
                    Row(
                      children: [
                        Expanded(
                          child: _sheetField(durCtrl, 'Duration', keyboardType: TextInputType.number),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1C2836),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: durationUnit,
                                isExpanded: true,
                                dropdownColor: const Color(0xFF1C2836),
                                style: const TextStyle(color: Colors.white),
                                items: const ['Days', 'Months', 'Years']
                                    .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                                    .toList(),
                                onChanged: (u) {
                                  if (u != null) setModalState(() => durationUnit = u);
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: const Color(0xFFEF4444),
                      title: const Text('Strict Cooldown ("Do Not Retake Yet")', style: TextStyle(color: Colors.white, fontSize: 13)),
                      subtitle: const Text('Displays warning badge while still active', style: TextStyle(color: Colors.white54, fontSize: 11)),
                      value: strictCooldown,
                      onChanged: (v) => setModalState(() => strictCooldown = v),
                    ),
                  ],

                  const SizedBox(height: 8),
                  _sheetField(facilityCtrl, 'Hospital / Clinic (Optional)'),
                  const SizedBox(height: 10),
                  _sheetField(doctorCtrl, 'Doctor in Charge (Optional)'),
                  const SizedBox(height: 10),
                  _sheetField(notesCtrl, 'Notes / Lot # / Follow-up (Optional)', maxLines: 2),

                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.tealAccent,
                        foregroundColor: const Color(0xFF00382E),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () async {
                        final title = titleCtrl.text.trim();
                        if (title.isEmpty) return;
                        int days = 0;
                        if (hasDuration) {
                          final rawNum = (int.tryParse(durCtrl.text.trim()) ?? 1).clamp(1, 36500);
                          days = durationUnit == 'Years'
                              ? rawNum * 365
                              : durationUnit == 'Months'
                                  ? rawNum * 30
                                  : rawNum;
                        }
                        final rec = MedicalRecord(
                          id: editing?.id ?? 'rec-${DateTime.now().millisecondsSinceEpoch}',
                          title: title,
                          category: category,
                          dateTaken: selectedDate,
                          durationDays: days,
                          strictCooldown: hasDuration && strictCooldown,
                          facility: facilityCtrl.text.trim(),
                          doctor: doctorCtrl.text.trim(),
                          notes: notesCtrl.text.trim(),
                        );
                        await widget.storage.addOrUpdateMedicalRecord(rec);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: Text(
                        editing == null ? 'Save Record' : 'Update Record',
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

  Widget _catChip(
    String label,
    MedicalRecordCategory val,
    MedicalRecordCategory current,
    ValueChanged<MedicalRecordCategory> onSelect,
  ) {
    final selected = val == current;
    return ChoiceChip(
      label: Text(label, style: TextStyle(color: selected ? const Color(0xFF00382E) : Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
      selected: selected,
      selectedColor: Colors.tealAccent,
      backgroundColor: const Color(0xFF1C2836),
      onSelected: (_) => onSelect(val),
    );
  }

  Widget _sheetField(TextEditingController ctrl, String label, {TextInputType? keyboardType, int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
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
    final all = widget.storage.medicalRecords;
    final filtered = all.where((r) {
      if (_filter == 'Vaccines') return r.category == MedicalRecordCategory.vaccineCooldown;
      if (_filter == 'Surgeries') return r.category == MedicalRecordCategory.surgeryVisit;
      if (_filter == 'Other') return r.category == MedicalRecordCategory.checkupOther;
      return true;
    }).toList();

    final activeCooldowns = all.where((r) => r.isActiveCooldown && r.strictCooldown).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0F151C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF141D26),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: widget.onOpenDrawer,
        ),
        title: const Text('Medical Records', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.tealAccent,
        foregroundColor: const Color(0xFF00382E),
        onPressed: () => _openAddOrEditSheet(),
        icon: const Icon(Icons.add),
        label: const Text('Add Record', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Active Cooldown Alert Strip
          if (activeCooldowns.isNotEmpty)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF2D1A1A),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.6)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined, color: Color(0xFFFF6B6B), size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${activeCooldowns.length} active protection / cooldown${activeCooldowns.length == 1 ? '' : 's'} — check before retaking doses.',
                      style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: ['All', 'Vaccines', 'Surgeries', 'Other'].map((f) {
                final selected = _filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      f == 'Vaccines' ? 'Vaccines & Cooldowns' : f == 'Surgeries' ? 'Surgeries & Visits' : f,
                      style: TextStyle(
                        color: selected ? const Color(0xFF00382E) : Colors.white70,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    selected: selected,
                    selectedColor: Colors.tealAccent,
                    backgroundColor: const Color(0xFF16212D),
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                );
              }).toList(),
            ),
          ),

          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.medical_services_outlined, size: 54, color: Colors.white24),
                          SizedBox(height: 12),
                          Text(
                            'No Medical Records Yet',
                            style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Log Anti-Tetanus shots, vaccines, long-acting meds, surgeries, or hospital visits so you never lose track of dates and cooldowns.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white54, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) => _buildRecordCard(filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordCard(MedicalRecord rec) {
    final icon = rec.category == MedicalRecordCategory.vaccineCooldown
        ? Icons.vaccines_outlined
        : rec.category == MedicalRecordCategory.surgeryVisit
            ? Icons.local_hospital_outlined
            : Icons.assignment_outlined;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _openAddOrEditSheet(editing: rec),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF16212D),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: rec.statusColor.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: rec.statusColor.withValues(alpha: 0.16),
                  child: Icon(icon, color: rec.statusColor, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(rec.title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                      Text(
                        '${rec.categoryLabel} • ${DateFormat('MMM dd, yyyy').format(rec.dateTaken)}',
                        style: const TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.white38, size: 20),
                  onPressed: () => widget.storage.deleteMedicalRecord(rec.id),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: rec.statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    rec.statusLabel,
                    style: TextStyle(color: rec.statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
                if (rec.isActiveCooldown && rec.strictCooldown)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF451A1A),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'DO NOT RETAKE YET',
                      style: TextStyle(color: Color(0xFFFF6B6B), fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                if (rec.expiryDate != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Until ${DateFormat('MMM dd, yyyy').format(rec.expiryDate!)}',
                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ),
              ],
            ),
            if (rec.facility.isNotEmpty || rec.doctor.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                [if (rec.facility.isNotEmpty) rec.facility, if (rec.doctor.isNotEmpty) 'Dr. ${rec.doctor}'].join(' • '),
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ],
            if (rec.notes.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(rec.notes, style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ],
        ),
      ),
    );
  }
}
