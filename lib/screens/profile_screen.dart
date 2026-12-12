import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/medical_record.dart';
import '../models/user_profile.dart';
import '../services/meds_storage.dart';

class ProfileScreen extends StatefulWidget {
  final MedsStorage storage;
  final VoidCallback onOpenDrawer;

  const ProfileScreen({
    super.key,
    required this.storage,
    required this.onOpenDrawer,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _birthPlaceCtrl;
  late TextEditingController _nationalityCtrl;
  late TextEditingController _addressCtrl;

  late TextEditingController _motherNameCtrl;
  late TextEditingController _motherContactCtrl;
  late TextEditingController _fatherNameCtrl;
  late TextEditingController _fatherContactCtrl;
  late TextEditingController _iceNameCtrl;
  late TextEditingController _iceRelCtrl;
  late TextEditingController _icePhoneCtrl;

  late TextEditingController _heightCtrl;
  late TextEditingController _weightCtrl;

  late TextEditingController _allergiesCtrl;
  late TextEditingController _conditionsCtrl;
  late TextEditingController _specialNeedsCtrl;
  late TextEditingController _insuranceCtrl;
  late TextEditingController _doctorCtrl;
  late TextEditingController _occupationCtrl;

  DateTime? _birthDate;
  String _sex = 'Not Set';
  String _civilStatus = 'Single';
  String _bloodType = 'Unknown';
  String _smoking = 'Never';
  String _alcohol = 'Never';
  late List<String> _familyHistory;

  static const _sexOptions = ['Not Set', 'Male', 'Female', 'Other'];
  static const _civilOptions = ['Single', 'Married', 'Widowed', 'Separated'];
  static const _bloodTypes = ['Unknown', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  static const _smokingOptions = ['Never', 'Former', 'Current'];
  static const _alcoholOptions = ['Never', 'Occasional', 'Regular'];
  static const _familyPresets = [
    'Hypertension',
    'Diabetes',
    'Heart Disease',
    'Asthma',
    'Stroke',
    'Cancer',
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.storage.profile;
    _nameCtrl = TextEditingController(text: p.fullName);
    _birthDate = p.birthDate;
    _birthPlaceCtrl = TextEditingController(text: p.placeOfBirth);
    _nationalityCtrl = TextEditingController(text: p.nationality);
    _addressCtrl = TextEditingController(text: p.address);

    _motherNameCtrl = TextEditingController(text: p.motherName);
    _motherContactCtrl = TextEditingController(text: p.motherContact);
    _fatherNameCtrl = TextEditingController(text: p.fatherName);
    _fatherContactCtrl = TextEditingController(text: p.fatherContact);
    _iceNameCtrl = TextEditingController(text: p.emergencyContactName);
    _iceRelCtrl = TextEditingController(text: p.emergencyContactRelation);
    _icePhoneCtrl = TextEditingController(text: p.emergencyContactPhone);

    _heightCtrl = TextEditingController(text: p.heightCm > 0 ? p.heightCm.toStringAsFixed(0) : '');
    _weightCtrl = TextEditingController(text: p.weightKg > 0 ? p.weightKg.toStringAsFixed(1) : '');

    _allergiesCtrl = TextEditingController(text: p.allergies);
    _conditionsCtrl = TextEditingController(text: p.conditions);
    _specialNeedsCtrl = TextEditingController(text: p.specialNeeds);
    _insuranceCtrl = TextEditingController(text: p.insuranceId);
    _doctorCtrl = TextEditingController(text: p.doctorNotes);
    _occupationCtrl = TextEditingController(text: p.occupation);

    _sex = _sexOptions.contains(p.sex) ? p.sex : 'Not Set';
    _civilStatus = _civilOptions.contains(p.civilStatus) ? p.civilStatus : 'Single';
    _bloodType = _bloodTypes.contains(p.bloodType) ? p.bloodType : 'Unknown';
    _smoking = _smokingOptions.contains(p.smokingStatus) ? p.smokingStatus : 'Never';
    _alcohol = _alcoholOptions.contains(p.alcoholStatus) ? p.alcoholStatus : 'Never';
    _familyHistory = List<String>.from(p.familyHistory);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _birthPlaceCtrl.dispose();
    _nationalityCtrl.dispose();
    _addressCtrl.dispose();
    _motherNameCtrl.dispose();
    _motherContactCtrl.dispose();
    _fatherNameCtrl.dispose();
    _fatherContactCtrl.dispose();
    _iceNameCtrl.dispose();
    _iceRelCtrl.dispose();
    _icePhoneCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _allergiesCtrl.dispose();
    _conditionsCtrl.dispose();
    _specialNeedsCtrl.dispose();
    _insuranceCtrl.dispose();
    _doctorCtrl.dispose();
    _occupationCtrl.dispose();
    super.dispose();
  }

  UserProfile _buildDraft() {
    return UserProfile(
      fullName: _nameCtrl.text.trim(),
      birthDate: _birthDate,
      placeOfBirth: _birthPlaceCtrl.text.trim(),
      sex: _sex,
      nationality: _nationalityCtrl.text.trim(),
      civilStatus: _civilStatus,
      address: _addressCtrl.text.trim(),
      motherName: _motherNameCtrl.text.trim(),
      motherContact: _motherContactCtrl.text.trim(),
      fatherName: _fatherNameCtrl.text.trim(),
      fatherContact: _fatherContactCtrl.text.trim(),
      emergencyContactName: _iceNameCtrl.text.trim(),
      emergencyContactRelation: _iceRelCtrl.text.trim(),
      emergencyContactPhone: _icePhoneCtrl.text.trim(),
      heightCm: double.tryParse(_heightCtrl.text.trim()) ?? 0,
      weightKg: double.tryParse(_weightCtrl.text.trim()) ?? 0,
      bloodType: _bloodType,
      allergies: _allergiesCtrl.text.trim(),
      conditions: _conditionsCtrl.text.trim(),
      specialNeeds: _specialNeedsCtrl.text.trim(),
      insuranceId: _insuranceCtrl.text.trim(),
      doctorNotes: _doctorCtrl.text.trim(),
      familyHistory: List<String>.from(_familyHistory),
      smokingStatus: _smoking,
      alcoholStatus: _alcohol,
      occupation: _occupationCtrl.text.trim(),
    );
  }

  Future<void> _saveProfile() async {
    await widget.storage.updateProfile(_buildDraft());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile saved'),
        backgroundColor: Color(0xFF00897B),
        duration: Duration(seconds: 1),
      ),
    );
  }

  Future<void> _copySmartSummary() async {
    final draft = _buildDraft();
    await widget.storage.updateProfile(draft);
    final buf = StringBuffer(draft.buildSummaryText());

    final activeMeds = widget.storage.reminders.where((r) => r.isActive).toList();
    if (activeMeds.isNotEmpty) {
      buf.writeln('\n--- Active Medications ---');
      for (final r in activeMeds) {
        buf.writeln('• ${r.medicine.name} (${r.medicine.dosage}) — ${r.schedule.summaryText}');
      }
    }

    final activeCooldowns = widget.storage.medicalRecords.where((r) => r.isActiveCooldown).toList();
    if (activeCooldowns.isNotEmpty) {
      buf.writeln('\n--- Active Vaccines & Cooldowns ---');
      for (final r in activeCooldowns) {
        buf.writeln('• ${r.title}: ${r.statusLabel}${r.strictCooldown ? ' [DO NOT RETAKE YET]' : ''}');
      }
    }

    final surgeries = widget.storage.medicalRecords
        .where((r) => r.category == MedicalRecordCategory.surgeryVisit)
        .toList();
    if (surgeries.isNotEmpty) {
      buf.writeln('\n--- Past Surgeries & Hospital Visits ---');
      for (final s in surgeries) {
        final dateStr = DateFormat('MMM dd, yyyy').format(s.dateTaken);
        final place = s.facility.isNotEmpty ? ' — ${s.facility}' : '';
        final doc = s.doctor.isNotEmpty ? ' (Dr. ${s.doctor})' : '';
        buf.writeln('• ${s.title} ($dateStr)$place$doc');
      }
    }

    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Smart Medical Summary copied to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _birthDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = _buildDraft();

    return Scaffold(
      backgroundColor: const Color(0xFF0F151C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF141D26),
        leading: IconButton(icon: const Icon(Icons.menu), onPressed: widget.onOpenDrawer),
        title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: 'Copy Smart Medical Summary',
            icon: const Icon(Icons.copy_rounded, color: Colors.tealAccent),
            onPressed: _copySmartSummary,
          ),
          TextButton(
            onPressed: _saveProfile,
            child: const Text('SAVE', style: TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
        children: [
          // Live Auto-Age, Auto-BMI & Blood Type Summary Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF162230), Color(0xFF1A2A3A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('AUTO AGE', style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                      const SizedBox(height: 4),
                      Text(draft.ageFormatted, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
                Container(width: 1, height: 42, color: Colors.white12),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('AUTO BMI', style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                      const SizedBox(height: 4),
                      Text(draft.bmiFormatted, style: TextStyle(color: draft.bmiColor, fontSize: 22, fontWeight: FontWeight.w900)),
                      Text(draft.bmiCategory, style: TextStyle(color: draft.bmiColor, fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Container(width: 1, height: 42, color: Colors.white12),
                const SizedBox(width: 12),
                Column(
                  children: [
                    const Text('BLOOD', style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF451A1A),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFEF4444)),
                      ),
                      child: Text(draft.bloodType,
                          style: const TextStyle(color: Color(0xFFFF6B6B), fontSize: 15, fontWeight: FontWeight.w900)),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (draft.allergies.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF3A1818),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFEF4444)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Color(0xFFFF6B6B)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('ALLERGIES: ${draft.allergies}',
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),
          _sectionTitle('IDENTITY & BIRTH CERTIFICATE'),
          const SizedBox(height: 8),
          _field(_nameCtrl, 'Full Name', Icons.person_outline),
          const SizedBox(height: 10),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _pickBirthDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
              decoration: BoxDecoration(color: const Color(0xFF16212D), borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  const Icon(Icons.cake_outlined, color: Colors.tealAccent, size: 20),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('Birthdate (Auto-Age)', style: TextStyle(color: Colors.white70, fontSize: 13))),
                  Text(draft.birthDateFormatted, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          _field(_birthPlaceCtrl, 'Place of Birth (City / Hospital)', Icons.location_city_outlined),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _dropdown('Sex', _sex, _sexOptions, (v) => setState(() => _sex = v))),
              const SizedBox(width: 10),
              Expanded(child: _dropdown('Status', _civilStatus, _civilOptions, (v) => setState(() => _civilStatus = v))),
            ],
          ),
          const SizedBox(height: 10),
          _field(_nationalityCtrl, 'Nationality / Citizenship', Icons.flag_outlined),
          const SizedBox(height: 10),
          _field(_addressCtrl, 'Current Home Address', Icons.home_outlined, maxLines: 2),

          const SizedBox(height: 20),
          _sectionTitle('PARENTS, GUARDIAN & EMERGENCY CONTACT (ICE)'),
          const SizedBox(height: 8),
          _field(_motherNameCtrl, 'Mother\'s Full Name', Icons.family_restroom_outlined),
          const SizedBox(height: 8),
          _field(_motherContactCtrl, 'Mother\'s Contact Number', Icons.phone_outlined, keyboardType: TextInputType.phone),
          const SizedBox(height: 12),
          _field(_fatherNameCtrl, 'Father\'s Full Name', Icons.family_restroom_outlined),
          const SizedBox(height: 8),
          _field(_fatherContactCtrl, 'Father\'s Contact Number', Icons.phone_outlined, keyboardType: TextInputType.phone),
          const SizedBox(height: 12),
          _field(_iceNameCtrl, 'Guardian / Emergency Contact (ICE) Name', Icons.contact_emergency_outlined),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _field(_iceRelCtrl, 'Relationship', Icons.group_outlined)),
              const SizedBox(width: 10),
              Expanded(child: _field(_icePhoneCtrl, 'ICE Phone', Icons.phone_in_talk_outlined, keyboardType: TextInputType.phone)),
            ],
          ),

          const SizedBox(height: 20),
          _sectionTitle('BODY METRICS & BLOOD TYPE'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _field(_heightCtrl, 'Height (cm)', Icons.height,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {})),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _field(_weightCtrl, 'Weight (kg)', Icons.monitor_weight_outlined,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {})),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _dropdown('Blood Type', _bloodType, _bloodTypes, (v) => setState(() => _bloodType = v)),

          const SizedBox(height: 20),
          _sectionTitle('MEDICAL CERTIFICATE & CLINICAL INFO'),
          const SizedBox(height: 8),
          _field(_allergiesCtrl, 'Allergies (Drugs, Food, etc.)', Icons.report_problem_outlined,
              maxLines: 2, onChanged: (_) => setState(() {})),
          const SizedBox(height: 10),
          _field(_conditionsCtrl, 'Medical Conditions (Asthma, Diabetes, etc.)', Icons.favorite_border, maxLines: 2),
          const SizedBox(height: 10),
          _field(_specialNeedsCtrl, 'Special Notes / Devices (Glasses, Inhaler, etc.)', Icons.accessibility_new_outlined),
          const SizedBox(height: 10),
          _field(_insuranceCtrl, 'PhilHealth / HMO / Insurance ID #', Icons.credit_card_outlined),
          const SizedBox(height: 10),
          _field(_doctorCtrl, 'Primary Doctor / Preferred Hospital', Icons.local_hospital_outlined, maxLines: 2),

          const SizedBox(height: 20),
          _sectionTitle('FAMILY MEDICAL HISTORY & LIFESTYLE'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _familyPresets.map((cond) {
              final sel = _familyHistory.contains(cond);
              return FilterChip(
                label: Text(cond, style: TextStyle(color: sel ? const Color(0xFF00382E) : Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
                selected: sel,
                selectedColor: Colors.tealAccent,
                backgroundColor: const Color(0xFF16212D),
                onSelected: (v) {
                  setState(() {
                    if (v) {
                      _familyHistory.add(cond);
                    } else {
                      _familyHistory.remove(cond);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _dropdown('Smoking', _smoking, _smokingOptions, (v) => setState(() => _smoking = v))),
              const SizedBox(width: 10),
              Expanded(child: _dropdown('Alcohol', _alcohol, _alcoholOptions, (v) => setState(() => _alcohol = v))),
            ],
          ),
          const SizedBox(height: 10),
          _field(_occupationCtrl, 'Occupation / Daily Routine', Icons.work_outline),

          const SizedBox(height: 22),
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.tealAccent,
                foregroundColor: const Color(0xFF00382E),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _saveProfile,
              icon: const Icon(Icons.save_rounded),
              label: const Text('Save Profile', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(color: Colors.tealAccent, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.3),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
    int maxLines = 1,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      maxLines: maxLines,
      onChanged: onChanged,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white60, fontSize: 12),
        prefixIcon: Icon(icon, color: Colors.tealAccent, size: 19),
        filled: true,
        fillColor: const Color(0xFF16212D),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _dropdown(String label, String value, List<String> items, ValueChanged<String> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFF16212D), borderRadius: BorderRadius.circular(14)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: const Color(0xFF16212D),
          style: const TextStyle(color: Colors.white, fontSize: 13),
          items: items.map((e) => DropdownMenuItem(value: e, child: Text('$label: $e'))).toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}
