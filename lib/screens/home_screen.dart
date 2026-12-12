import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/dose_log.dart';
import '../models/reminder.dart';
import '../models/visit_reminder.dart';
import '../services/meds_storage.dart';

/// Dedicated Smart Dashboard: shows ONLY important & urgent items
/// (Health Snapshot, Due-Soon Meds, Upcoming Visits, Active Cooldown Warnings).
class HomeScreen extends StatefulWidget {
  final MedsStorage storage;
  final VoidCallback? onOpenDrawer;
  final ValueChanged<int>? onNavigateSection;

  const HomeScreen({
    super.key,
    required this.storage,
    this.onOpenDrawer,
    this.onNavigateSection,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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

  @override
  Widget build(BuildContext context) {
    final storage = widget.storage;
    final profile = storage.profile;
    final now = DateTime.now();

    // Medicines due within 3 hours (or overdue)
    final dueSoonMeds = storage.reminders.where((r) {
      if (!r.isActive) return false;
      final diff = r.nextAlarmTime.difference(now);
      return diff.inHours <= 3;
    }).toList()
      ..sort((a, b) => a.nextAlarmTime.compareTo(b.nextAlarmTime));

    // Hospital / Clinic Visits within 3 days (or overdue)
    final upcomingVisits = storage.visitReminders.where((v) => v.isUpcomingSoon || v.isPastDue).toList()
      ..sort((a, b) => a.visitDateTime.compareTo(b.visitDateTime));

    // Important active cooldowns & expiring/expired vaccines
    final importantRecords = storage.medicalRecords
        .where((r) => (r.isActiveCooldown && r.strictCooldown) || r.isExpiringSoon || r.isExpired)
        .toList();

    final adherencePercent = (storage.todayAdherenceRate * 100).toInt();

    return Scaffold(
      backgroundColor: const Color(0xFF0F151C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF141D26),
        leading: widget.onOpenDrawer != null
            ? IconButton(icon: const Icon(Icons.menu), onPressed: widget.onOpenDrawer)
            : null,
        title: Row(
          children: [
            Image.asset('assets/icon/medstime_icon.png', width: 26, height: 26),
            const SizedBox(width: 10),
            const Text('MedsTime!', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
        children: [
          // 1. Quick Health Snapshot (Tap -> Profile)
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => widget.onNavigateSection?.call(4), // Profile
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF162230), Color(0xFF1B2B3C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.fullName.isEmpty ? 'Set Up Your Profile' : profile.fullName,
                              style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Age: ${profile.ageFormatted}  •  BMI: ${profile.bmiFormatted} (${profile.bmiCategory})',
                              style: const TextStyle(color: Colors.white60, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF451A1A),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFEF4444)),
                        ),
                        child: Text(
                          profile.bloodType,
                          style: const TextStyle(color: Color(0xFFFF6B6B), fontSize: 14, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                  if (profile.allergies.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3A1818),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: Color(0xFFFF6B6B), size: 16),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'ALLERGIES: ${profile.allergies}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          // 2. Coming Up Soon (Urgent Meds + Upcoming Visits)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'COMING UP SOON',
                style: TextStyle(color: Colors.tealAccent, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.3),
              ),
              TextButton(
                onPressed: () => widget.onNavigateSection?.call(1), // Reminders
                child: const Text('All Reminders →', style: TextStyle(color: Colors.white60, fontSize: 12)),
              ),
            ],
          ),

          if (dueSoonMeds.isEmpty && upcomingVisits.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF16212D),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: Color(0xFF34C759), size: 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('All Clear Right Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                        SizedBox(height: 2),
                        Text(
                          'No medicines due within 3 hours and no hospital visits in the next 3 days.',
                          style: TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else ...[
            ...upcomingVisits.map(_buildUrgentVisitTile),
            ...dueSoonMeds.map(_buildUrgentMedTile),
          ],

          // 3. Active Cooldowns & Expiring Vaccines
          if (importantRecords.isNotEmpty) ...[
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'ACTIVE COOLDOWNS & VACCINES',
                  style: TextStyle(color: Color(0xFFFF6B6B), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.3),
                ),
                TextButton(
                  onPressed: () => widget.onNavigateSection?.call(5), // Medical Records
                  child: const Text('Records →', style: TextStyle(color: Colors.white60, fontSize: 12)),
                ),
              ],
            ),
            ...importantRecords.take(4).map((rec) {
              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => widget.onNavigateSection?.call(5),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16212D),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: rec.statusColor.withValues(alpha: 0.45)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.shield_outlined, color: rec.statusColor, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(rec.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                            Text(rec.statusLabel, style: TextStyle(color: rec.statusColor, fontSize: 11, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      if (rec.isActiveCooldown && rec.strictCooldown)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: const Color(0xFF451A1A), borderRadius: BorderRadius.circular(6)),
                          child: const Text('NO RETAKE', style: TextStyle(color: Color(0xFFFF6B6B), fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ],

          const SizedBox(height: 20),

          // 4. Today's Adherence + Quick Actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF16212D),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white10),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.tealAccent.withValues(alpha: 0.15),
                  child: Text(
                    '$adherencePercent%',
                    style: const TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Today\'s Adherence', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                      Text(
                        '${storage.reminders.where((r) => r.isActive).length} active meds • ${storage.visitReminders.where((v) => !v.isCompleted).length} upcoming visits',
                        style: const TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _quickActionBtn(
                  icon: Icons.alarm_add_rounded,
                  label: 'Reminders',
                  color: Colors.tealAccent,
                  onTap: () => widget.onNavigateSection?.call(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _quickActionBtn(
                  icon: Icons.medical_services_outlined,
                  label: 'Records',
                  color: const Color(0xFFFF6B6B),
                  onTap: () => widget.onNavigateSection?.call(5),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _quickActionBtn(
                  icon: Icons.badge_outlined,
                  label: 'Profile',
                  color: const Color(0xFFF59E0B),
                  onTap: () => widget.onNavigateSection?.call(4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUrgentMedTile(Reminder r) {
    final diff = r.nextAlarmTime.difference(DateTime.now());
    final dueLabel = diff.isNegative
        ? 'Due now'
        : diff.inHours > 0
            ? 'In ${diff.inHours}h ${diff.inMinutes % 60}m'
            : 'In ${diff.inMinutes}m';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF16212D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: diff.isNegative ? const Color(0xFFEF4444) : Colors.tealAccent.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: r.medicine.color.withValues(alpha: 0.2),
            child: Icon(Icons.medication_rounded, color: r.medicine.color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${r.medicine.name} (${r.medicine.dosage})',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                Text('$dueLabel • ${DateFormat('hh:mm a').format(r.nextAlarmTime)}',
                    style: TextStyle(color: diff.isNegative ? const Color(0xFFFF6B6B) : Colors.tealAccent, fontSize: 12)),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.tealAccent,
              foregroundColor: const Color(0xFF00382E),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => widget.storage.logDose(r, DoseAction.taken),
            child: const Text('Take', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildUrgentVisitTile(VisitReminder v) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF16212D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: Color(0x2238BDF8),
            child: Icon(Icons.local_hospital_rounded, color: Color(0xFF38BDF8), size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Visit: ${v.title}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                Text(
                  '${v.countdownLabel} • ${v.formattedDateTime}${v.doctor.isNotEmpty ? ' • Dr. ${v.doctor}' : ''}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 11),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => widget.storage.completeVisit(v, logToMedicalRecords: true),
            child: const Text('Done', style: TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _quickActionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF16212D),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
