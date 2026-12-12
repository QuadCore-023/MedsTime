import 'package:flutter/material.dart';

enum MedicalRecordCategory {
  vaccineCooldown,
  surgeryVisit,
  checkupOther,
}

class MedicalRecordPreset {
  final String title;
  final int durationDays;
  final bool strictCooldown;
  final String defaultNotes;

  const MedicalRecordPreset({
    required this.title,
    required this.durationDays,
    required this.strictCooldown,
    required this.defaultNotes,
  });
}

class MedicalRecord {
  final String id;
  final String title;
  final MedicalRecordCategory category;
  final DateTime dateTaken;
  final int durationDays; // 0 = no expiration/cooldown (e.g. surgery or checkup)
  final bool strictCooldown; // true = warns "Do Not Retake Yet" while active
  final String facility;
  final String doctor;
  final String notes;

  const MedicalRecord({
    required this.id,
    required this.title,
    required this.category,
    required this.dateTaken,
    this.durationDays = 0,
    this.strictCooldown = false,
    this.facility = '',
    this.doctor = '',
    this.notes = '',
  });

  bool get hasDuration => durationDays > 0;

  DateTime? get expiryDate => hasDuration ? dateTaken.add(Duration(days: durationDays)) : null;

  int get daysRemaining {
    final exp = expiryDate;
    if (exp == null) return 0;
    return exp.difference(DateTime.now()).inDays;
  }

  bool get isExpired => hasDuration && DateTime.now().isAfter(expiryDate!);

  bool get isExpiringSoon => hasDuration && !isExpired && daysRemaining <= 30;

  bool get isActiveCooldown => hasDuration && !isExpired;

  String get statusLabel {
    if (!hasDuration) {
      return category == MedicalRecordCategory.surgeryVisit ? 'Recorded Event' : 'Logged';
    }
    if (isExpired) return 'Expired / Booster Due';
    final days = daysRemaining;
    if (days >= 365) {
      final yrs = days ~/ 365;
      final remMonths = (days % 365) ~/ 30;
      return remMonths > 0 ? 'Active • ${yrs}y ${remMonths}m left' : 'Active • ${yrs}y left';
    }
    if (days >= 30) {
      final months = days ~/ 30;
      final remDays = days % 30;
      return remDays > 0 ? 'Active • ${months}m ${remDays}d left' : 'Active • ${months}m left';
    }
    return days <= 0 ? 'Expires today' : 'Expiring • ${days}d left';
  }

  Color get statusColor {
    if (!hasDuration) return const Color(0xFF38BDF8);
    if (isExpired) return const Color(0xFFEF4444);
    if (isExpiringSoon) return const Color(0xFFF59E0B);
    return const Color(0xFF34C759);
  }

  String get categoryLabel {
    switch (category) {
      case MedicalRecordCategory.vaccineCooldown:
        return 'Vaccine / Long-Acting';
      case MedicalRecordCategory.surgeryVisit:
        return 'Surgery / Hospital Visit';
      case MedicalRecordCategory.checkupOther:
        return 'Checkup / Lab / Other';
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category.name,
        'dateTaken': dateTaken.toIso8601String(),
        'durationDays': durationDays,
        'strictCooldown': strictCooldown,
        'facility': facility,
        'doctor': doctor,
        'notes': notes,
      };

  factory MedicalRecord.fromJson(Map<String, dynamic> json) {
    MedicalRecordCategory cat = MedicalRecordCategory.vaccineCooldown;
    final rawCat = json['category'] as String? ?? '';
    if (rawCat == 'surgeryVisit') cat = MedicalRecordCategory.surgeryVisit;
    if (rawCat == 'checkupOther') cat = MedicalRecordCategory.checkupOther;

    return MedicalRecord(
      id: json['id'] as String? ?? 'rec-${DateTime.now().millisecondsSinceEpoch}',
      title: json['title'] as String? ?? 'Medical Record',
      category: cat,
      dateTaken: DateTime.tryParse(json['dateTaken'] as String? ?? '') ?? DateTime.now(),
      durationDays: (json['durationDays'] as num?)?.toInt() ?? 0,
      strictCooldown: json['strictCooldown'] as bool? ?? false,
      facility: json['facility'] as String? ?? '',
      doctor: json['doctor'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
    );
  }

  static const List<MedicalRecordPreset> quickPresets = [
    MedicalRecordPreset(
      title: 'Anti-Tetanus (Tetanus Toxoid)',
      durationDays: 1825, // 5 years
      strictCooldown: true,
      defaultNotes: 'Standard 5-year protection window (booster after 5 yrs for wounds, 10 yrs routine).',
    ),
    MedicalRecordPreset(
      title: 'Anti-Tetanus (10-Year Routine)',
      durationDays: 3650, // 10 years
      strictCooldown: true,
      defaultNotes: 'Full 10-year routine tetanus protection.',
    ),
    MedicalRecordPreset(
      title: 'Anti-Rabies Vaccine / Booster',
      durationDays: 365, // 1 year
      strictCooldown: true,
      defaultNotes: 'Track booster validity and clinic dose schedule.',
    ),
    MedicalRecordPreset(
      title: 'Flu Vaccine (Annual)',
      durationDays: 365, // 1 year
      strictCooldown: false,
      defaultNotes: 'Annual influenza immunization.',
    ),
    MedicalRecordPreset(
      title: 'Antibiotic Course Cooldown',
      durationDays: 30,
      strictCooldown: true,
      defaultNotes: 'Avoid repeating same antibiotic without doctor clearance.',
    ),
  ];
}
