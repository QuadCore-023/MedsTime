import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  late TextEditingController _ageCtrl;
  late TextEditingController _heightCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _allergiesCtrl;
  late TextEditingController _conditionsCtrl;
  late TextEditingController _iceNameCtrl;
  late TextEditingController _icePhoneCtrl;
  late TextEditingController _doctorCtrl;

  String _sex = 'Not Set';
  String _bloodType = 'Unknown';

  static const _sexOptions = ['Not Set', 'Male', 'Female', 'Other'];
  static const _bloodTypes = ['Unknown', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  @override
  void initState() {
    super.initState();
    final p = widget.storage.profile;
    _nameCtrl = TextEditingController(text: p.fullName);
    _ageCtrl = TextEditingController(text: p.age > 0 ? p.age.toString() : '');
    _heightCtrl = TextEditingController(text: p.heightCm > 0 ? p.heightCm.toStringAsFixed(0) : '');
    _weightCtrl = TextEditingController(text: p.weightKg > 0 ? p.weightKg.toStringAsFixed(1) : '');
    _allergiesCtrl = TextEditingController(text: p.allergies);
    _conditionsCtrl = TextEditingController(text: p.conditions);
    _iceNameCtrl = TextEditingController(text: p.emergencyContactName);
    _icePhoneCtrl = TextEditingController(text: p.emergencyContactPhone);
    _doctorCtrl = TextEditingController(text: p.doctorNotes);
    _sex = _sexOptions.contains(p.sex) ? p.sex : 'Not Set';
    _bloodType = _bloodTypes.contains(p.bloodType) ? p.bloodType : 'Unknown';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _allergiesCtrl.dispose();
    _conditionsCtrl.dispose();
    _iceNameCtrl.dispose();
    _icePhoneCtrl.dispose();
    _doctorCtrl.dispose();
    super.dispose();
  }

  UserProfile _buildDraft() {
    return UserProfile(
      fullName: _nameCtrl.text.trim(),
      age: int.tryParse(_ageCtrl.text.trim()) ?? 0,
      sex: _sex,
      heightCm: double.tryParse(_heightCtrl.text.trim()) ?? 0,
      weightKg: double.tryParse(_weightCtrl.text.trim()) ?? 0,
      bloodType: _bloodType,
      allergies: _allergiesCtrl.text.trim(),
      conditions: _conditionsCtrl.text.trim(),
      emergencyContactName: _iceNameCtrl.text.trim(),
      emergencyContactPhone: _icePhoneCtrl.text.trim(),
      doctorNotes: _doctorCtrl.text.trim(),
    );
  }

  Future<void> _saveProfile() async {
    final draft = _buildDraft();
    await widget.storage.updateProfile(draft);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile saved'),
        backgroundColor: Color(0xFF00897B),
        duration: Duration(seconds: 1),
      ),
    );
  }

  Future<void> _copySummary() async {
    final draft = _buildDraft();
    await widget.storage.updateProfile(draft);
    final activeCooldowns = widget.storage.medicalRecords.where((r) => r.isActiveCooldown).toList();
    final buf = StringBuffer(draft.buildSummaryText());
    if (activeCooldowns.isNotEmpty) {
      buf.writeln('\n--- Active Vaccines / Cooldowns ---');
      for (final r in activeCooldowns) {
        buf.writeln('• ${r.title}: ${r.statusLabel}${r.strictCooldown ? ' [DO NOT RETAKE]' : ''}');
      }
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Medical summary copied to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final draft = _buildDraft();

    return Scaffold(
      backgroundColor: const Color(0xFF0F151C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF141D26),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: widget.onOpenDrawer,
        ),
        title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: 'Copy Medical Summary',
            icon: const Icon(Icons.copy_rounded, color: Colors.tealAccent),
            onPressed: _copySummary,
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
          // Live Auto-BMI & Blood Type Summary Card
          Container(
            padding: const EdgeInsets.all(18),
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
                      const Text(
                        'AUTO BMI',
                        style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            draft.bmiFormatted,
                            style: TextStyle(
                              color: draft.bmiColor,
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: draft.bmiColor.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                draft.bmiCategory,
                                style: TextStyle(color: draft.bmiColor, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(width: 1, height: 52, color: Colors.white12),
                const SizedBox(width: 16),
                Column(
                  children: [
                    const Text(
                      'BLOOD TYPE',
                      style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.1),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF451A1A),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFEF4444)),
                      ),
                      child: Text(
                        draft.bloodType,
                        style: const TextStyle(color: Color(0xFFFF6B6B), fontSize: 18, fontWeight: FontWeight.w900),
                      ),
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
                    child: Text(
                      'ALLERGIES: ${draft.allergies}',
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),
          _sectionTitle('PERSONAL DETAILS'),
          const SizedBox(height: 8),
          _field(_nameCtrl, 'Full Name', Icons.person_outline),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _field(_ageCtrl, 'Age', Icons.cake_outlined, keyboardType: TextInputType.number),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _dropdown('Sex', _sex, _sexOptions, (v) => setState(() => _sex = v)),
              ),
            ],
          ),

          const SizedBox(height: 20),
          _sectionTitle('BODY METRICS & BLOOD TYPE'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _field(
                  _heightCtrl,
                  'Height (cm)',
                  Icons.height,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _field(
                  _weightCtrl,
                  'Weight (kg)',
                  Icons.monitor_weight_outlined,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _dropdown('Blood Type', _bloodType, _bloodTypes, (v) => setState(() => _bloodType = v)),

          const SizedBox(height: 20),
          _sectionTitle('CRITICAL MEDICAL INFO'),
          const SizedBox(height: 8),
          _field(_allergiesCtrl, 'Allergies (Drugs, Food, etc.)', Icons.report_problem_outlined,
              maxLines: 2, onChanged: (_) => setState(() {})),
          const SizedBox(height: 10),
          _field(_conditionsCtrl, 'Medical Conditions (Asthma, Diabetes, etc.)', Icons.favorite_border, maxLines: 2),

          const SizedBox(height: 20),
          _sectionTitle('EMERGENCY CONTACT (ICE) & DOCTOR'),
          const SizedBox(height: 8),
          _field(_iceNameCtrl, 'Emergency Contact Name', Icons.contact_emergency_outlined),
          const SizedBox(height: 10),
          _field(_icePhoneCtrl, 'Emergency Contact Phone', Icons.phone_outlined, keyboardType: TextInputType.phone),
          const SizedBox(height: 10),
          _field(_doctorCtrl, 'Primary Doctor / Hospital Notes', Icons.local_hospital_outlined, maxLines: 2),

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
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white60, fontSize: 13),
        prefixIcon: Icon(icon, color: Colors.tealAccent, size: 20),
        filled: true,
        fillColor: const Color(0xFF16212D),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _dropdown(String label, String value, List<String> items, ValueChanged<String> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF16212D),
        borderRadius: BorderRadius.circular(14),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: const Color(0xFF16212D),
          style: const TextStyle(color: Colors.white, fontSize: 14),
          items: items.map((e) => DropdownMenuItem(value: e, child: Text('$label: $e'))).toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}
