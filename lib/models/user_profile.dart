import 'package:flutter/material.dart';

class UserProfile {
  final String fullName;
  final int age;
  final String sex;
  final double heightCm;
  final double weightKg;
  final String bloodType;
  final String allergies;
  final String conditions;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String doctorNotes;

  const UserProfile({
    this.fullName = '',
    this.age = 0,
    this.sex = 'Not Set',
    this.heightCm = 0,
    this.weightKg = 0,
    this.bloodType = 'Unknown',
    this.allergies = '',
    this.conditions = '',
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
    this.doctorNotes = '',
  });

  double? get bmi {
    if (heightCm <= 0 || weightKg <= 0) return null;
    final meters = heightCm / 100.0;
    return weightKg / (meters * meters);
  }

  String get bmiFormatted {
    final v = bmi;
    if (v == null) return '--';
    return v.toStringAsFixed(1);
  }

  String get bmiCategory {
    final v = bmi;
    if (v == null) return 'Enter height & weight';
    if (v < 18.5) return 'Underweight';
    if (v < 25.0) return 'Normal';
    if (v < 30.0) return 'Overweight';
    return 'Obese';
  }

  Color get bmiColor {
    final v = bmi;
    if (v == null) return const Color(0xFF8E8E93);
    if (v < 18.5) return const Color(0xFF38BDF8);
    if (v < 25.0) return const Color(0xFF34C759);
    if (v < 30.0) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  UserProfile copyWith({
    String? fullName,
    int? age,
    String? sex,
    double? heightCm,
    double? weightKg,
    String? bloodType,
    String? allergies,
    String? conditions,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? doctorNotes,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
      sex: sex ?? this.sex,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      bloodType: bloodType ?? this.bloodType,
      allergies: allergies ?? this.allergies,
      conditions: conditions ?? this.conditions,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone: emergencyContactPhone ?? this.emergencyContactPhone,
      doctorNotes: doctorNotes ?? this.doctorNotes,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'age': age,
        'sex': sex,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'bloodType': bloodType,
        'allergies': allergies,
        'conditions': conditions,
        'emergencyContactName': emergencyContactName,
        'emergencyContactPhone': emergencyContactPhone,
        'doctorNotes': doctorNotes,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      fullName: json['fullName'] as String? ?? '',
      age: (json['age'] as num?)?.toInt() ?? 0,
      sex: json['sex'] as String? ?? 'Not Set',
      heightCm: (json['heightCm'] as num?)?.toDouble() ?? 0,
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 0,
      bloodType: json['bloodType'] as String? ?? 'Unknown',
      allergies: json['allergies'] as String? ?? '',
      conditions: json['conditions'] as String? ?? '',
      emergencyContactName: json['emergencyContactName'] as String? ?? '',
      emergencyContactPhone: json['emergencyContactPhone'] as String? ?? '',
      doctorNotes: json['doctorNotes'] as String? ?? '',
    );
  }

  String buildSummaryText() {
    final buf = StringBuffer();
    buf.writeln('=== MEDICAL PROFILE (MedsTime!) ===');
    buf.writeln('Name: ${fullName.isEmpty ? 'Not set' : fullName}');
    if (age > 0) buf.writeln('Age: $age | Sex: $sex');
    buf.writeln('Blood Type: $bloodType');
    if (heightCm > 0 || weightKg > 0) {
      buf.writeln('Height: ${heightCm.toStringAsFixed(0)} cm | Weight: ${weightKg.toStringAsFixed(1)} kg | BMI: $bmiFormatted ($bmiCategory)');
    }
    if (allergies.isNotEmpty) buf.writeln('ALLERGIES: $allergies');
    if (conditions.isNotEmpty) buf.writeln('Conditions: $conditions');
    if (emergencyContactName.isNotEmpty || emergencyContactPhone.isNotEmpty) {
      buf.writeln('Emergency Contact (ICE): $emergencyContactName ($emergencyContactPhone)');
    }
    if (doctorNotes.isNotEmpty) buf.writeln('Doctor / Notes: $doctorNotes');
    return buf.toString().trim();
  }
}
