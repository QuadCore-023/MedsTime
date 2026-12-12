import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/meds_storage.dart';

class AppDrawer extends StatefulWidget {
  final MedsStorage storage;
  final int activeIndex;
  final ValueChanged<int> onSelectSection;

  const AppDrawer({
    super.key,
    required this.storage,
    required this.activeIndex,
    required this.onSelectSection,
  });

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<_SearchHit> _runGlobalSearch(String raw) {
    final q = raw.trim().toLowerCase();
    if (q.isEmpty) return [];

    final hits = <_SearchHit>[];
    final storage = widget.storage;
    final p = storage.profile;

    // 1. Profile & Vitals (BMI, blood type, height, weight, allergies, emergency)
    if (q.contains('bmi') || q.contains('height') || q.contains('weight')) {
      hits.add(_SearchHit(
        title: 'BMI: ${p.bmiFormatted} (${p.bmiCategory})',
        subtitle: p.heightCm > 0 ? '${p.heightCm.toStringAsFixed(0)} cm • ${p.weightKg.toStringAsFixed(1)} kg' : 'Tap to enter vitals',
        icon: Icons.monitor_weight_outlined,
        color: p.bmiColor,
        sectionIndex: 3,
      ));
    }
    if (q.contains('blood') || (p.bloodType.toLowerCase().contains(q) && p.bloodType != 'Unknown')) {
      hits.add(_SearchHit(
        title: 'Blood Type: ${p.bloodType}',
        subtitle: 'Personal Medical Profile',
        icon: Icons.bloodtype_outlined,
        color: const Color(0xFFFF6B6B),
        sectionIndex: 3,
      ));
    }
    if (q.contains('allerg') || (p.allergies.isNotEmpty && p.allergies.toLowerCase().contains(q))) {
      hits.add(_SearchHit(
        title: 'Allergies',
        subtitle: p.allergies.isEmpty ? 'None recorded' : p.allergies,
        icon: Icons.warning_amber_rounded,
        color: const Color(0xFFF59E0B),
        sectionIndex: 3,
      ));
    }
    if (q.contains('emerg') || q.contains('ice') || q.contains('contact') || q.contains('doctor')) {
      hits.add(_SearchHit(
        title: 'Emergency Contact & Doctor',
        subtitle: p.emergencyContactName.isEmpty ? 'Tap to set ICE contact' : '${p.emergencyContactName} (${p.emergencyContactPhone})',
        icon: Icons.contact_emergency_outlined,
        color: Colors.tealAccent,
        sectionIndex: 3,
      ));
    }

    // 2. Active Reminders
    for (final r in storage.reminders) {
      if (r.medicine.name.toLowerCase().contains(q) || r.note.toLowerCase().contains(q)) {
        hits.add(_SearchHit(
          title: '${r.medicine.name} (${r.medicine.dosage})',
          subtitle: 'Reminder • ${r.isActive ? 'Next: ${DateFormat('hh:mm a').format(r.nextAlarmTime)}' : 'Paused'}',
          icon: Icons.alarm,
          color: Colors.tealAccent,
          sectionIndex: 0,
        ));
      }
    }

    // 3. Medical Records (Vaccines, Cooldowns, Surgeries)
    for (final rec in storage.medicalRecords) {
      if (rec.title.toLowerCase().contains(q) ||
          rec.categoryLabel.toLowerCase().contains(q) ||
          rec.facility.toLowerCase().contains(q) ||
          rec.notes.toLowerCase().contains(q)) {
        hits.add(_SearchHit(
          title: rec.title,
          subtitle: 'Medical Record • ${rec.statusLabel}',
          icon: Icons.medical_services_outlined,
          color: rec.statusColor,
          sectionIndex: 4,
        ));
      }
    }

    // 4. Daily Dose Log
    for (final log in storage.logs.take(30)) {
      if (log.medicineName.toLowerCase().contains(q) || log.note.toLowerCase().contains(q)) {
        hits.add(_SearchHit(
          title: '${log.medicineName} (${log.action.name.toUpperCase()})',
          subtitle: 'Daily Log • ${DateFormat('MMM dd, hh:mm a').format(log.timestamp)}',
          icon: Icons.check_circle_outline,
          color: const Color(0xFF34C759),
          sectionIndex: 2,
        ));
      }
    }

    // 5. Medicine Library
    for (final m in storage.library) {
      if (m.name.toLowerCase().contains(q) || m.category.toLowerCase().contains(q)) {
        hits.add(_SearchHit(
          title: m.name,
          subtitle: 'Medicines • ${m.dosage} • ${m.category}',
          icon: Icons.medication_outlined,
          color: m.color,
          sectionIndex: 1,
        ));
      }
    }

    return hits.take(12).toList();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.storage.profile;
    final hits = _runGlobalSearch(_query);

    return Drawer(
      backgroundColor: const Color(0xFF101720),
      child: SafeArea(
        child: Column(
          children: [
            // Header: User Quick Glance (Tap -> Profile)
            InkWell(
              onTap: () {
                Navigator.pop(context);
                widget.onSelectSection(3);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                decoration: const BoxDecoration(
                  color: Color(0xFF141D26),
                  border: Border(bottom: BorderSide(color: Colors.white10)),
                ),
                child: Row(
                  children: [
                    Image.asset('assets/icon/medstime_icon.png', width: 42, height: 42),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.fullName.isEmpty ? 'MedsTime!' : p.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Blood: ${p.bloodType}  •  BMI: ${p.bmiFormatted}',
                            style: const TextStyle(color: Colors.tealAccent, fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.white38, size: 20),
                  ],
                ),
              ),
            ),

            // Global Search Bar inside Sidebar
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              child: TextField(
                controller: _searchCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Search meds, BMI, tetanus, logs...',
                  hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
                  prefixIcon: const Icon(Icons.search, color: Colors.tealAccent, size: 19),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, color: Colors.white54, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFF182432),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),

            // Either Global Search Results OR Clean Navigation List
            Expanded(
              child: _query.trim().isNotEmpty
                  ? hits.isEmpty
                      ? const Center(
                          child: Text('No matching records found.', style: TextStyle(color: Colors.white38, fontSize: 13)),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          itemCount: hits.length,
                          itemBuilder: (ctx, i) {
                            final h = hits[i];
                            return ListTile(
                              dense: true,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              leading: Icon(h.icon, color: h.color, size: 20),
                              title: Text(h.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                              subtitle: Text(h.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white54, fontSize: 11)),
                              onTap: () {
                                Navigator.pop(context);
                                widget.onSelectSection(h.sectionIndex);
                              },
                            );
                          },
                        )
                  : ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      children: [
                        _groupLabel('DAILY CARE'),
                        _navTile(0, 'Home', 'Alarms & today\'s schedule', Icons.alarm_rounded, Colors.tealAccent),
                        _navTile(1, 'Medicines', 'Medicine library & dosages', Icons.medication_rounded, Colors.lightBlueAccent),
                        _navTile(2, 'Daily Log', 'Taken & missed daily doses', Icons.checklist_rounded, const Color(0xFF34C759)),

                        const SizedBox(height: 12),
                        _groupLabel('HEALTH & RECORDS'),
                        _navTile(3, 'Profile', 'Vitals, Auto-BMI, blood & ICE', Icons.badge_rounded, const Color(0xFFF59E0B)),
                        _navTile(4, 'Medical Records', 'Vaccines, cooldowns & surgeries', Icons.medical_services_rounded, const Color(0xFFFF5252)),

                        const SizedBox(height: 12),
                        _groupLabel('APP'),
                        _navTile(5, 'Settings', 'Permissions, audio & about', Icons.settings_rounded, Colors.white70),
                      ],
                    ),
            ),

            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('MedsTime! v0.1 • QuadCore', style: TextStyle(color: Colors.white30, fontSize: 11)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _groupLabel(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.4),
      ),
    );
  }

  Widget _navTile(int index, String title, String subtitle, IconData icon, Color accent) {
    final selected = widget.activeIndex == index;
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: selected ? accent.withValues(alpha: 0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(icon, color: selected ? accent : Colors.white54, size: 22),
        title: Text(
          title,
          style: TextStyle(
            color: selected ? Colors.white : Colors.white70,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            fontSize: 14,
          ),
        ),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 11)),
        onTap: () {
          Navigator.pop(context);
          widget.onSelectSection(index);
        },
      ),
    );
  }
}

class _SearchHit {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final int sectionIndex;

  _SearchHit({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.sectionIndex,
  });
}
