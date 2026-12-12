import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class UserProfile {
  // 1. Identity & Birth Certificate Info
  final String fullName;
  final DateTime? birthDate;
  final String placeOfBirth;
  final String sex;
  final String nationality;
  final String civilStatus;
  final String address;

  // 2. Parents, Guardian & Emergency Contact (ICE)
  final String motherName;
  final String motherContact;
  final String fatherName;
  final String fatherContact;
  final String emergencyContactName;
  final String emergencyContactRelation;
  final String emergencyContactPhone;

  // 3. Body Metrics & Blood Type
  final double heightCm;
  final double weightKg;
  final String bloodType;

  // 4. Medical Certificate & Clinical Info
  final String allergies;
  final String conditions;
  final String specialNeeds;
  final String insuranceId;
  final String doctorNotes;

  // 5. Family History & Lifestyle
  final List<String> familyHistory;
  final String smokingStatus;
  final String alcoholStatus;
  final String occupation;

  const UserProfile({
    this.fullName = '',
    this.birthDate,
    this.placeOfBirth = '',
    this.sex = 'Not Set',
    this.nationality = '',
    this.civilStatus = 'Single',
    this.address = '',
    this.motherName = '',
    this.motherContact = '',
    this.fatherName = '',
    this.fatherContact = '',
    this.emergencyContactName = '',
    this.emergencyContactRelation = '',
    this.emergencyContactPhone = '',
    this.heightCm = 0,
    this.weightKg = 0,
    this.bloodType = 'Unknown',
    this.allergies = '',
    this.conditions = '',
    this.specialNeeds = '',
    this.insuranceId = '',
    this.doctorNotes = '',
    this.familyHistory = const [],
    this.smokingStatus = 'Never',
    this.alcoholStatus = 'Never',
    this.occupation = '',
  });

  /// Automatically calculates exact age from [birthDate].
  int? get autoAge {
    final dob = birthDate;
    if (dob == null) return null;
    final now = DateTime.now();
    int years = now.year - dob.year;
    if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
      years--;
    }
    return years < 0 ? 0 : years;
  }

  String get ageFormatted => autoAge != null ? '$autoAge yrs' : '--';

  String get birthDateFormatted =>
      birthDate != null ? DateFormat('MMM dd, yyyy').format(birthDate!) : 'Not Set';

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

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'birthDate': birthDate?.toIso8601String(),
        'placeOfBirth': placeOfBirth,
        'sex': sex,
        'nationality': nationality,
        'civilStatus': civilStatus,
        'address': address,
        'motherName': motherName,
        'motherContact': motherContact,
        'fatherName': fatherName,
        'fatherContact': fatherContact,
        'emergencyContactName': emergencyContactName,
        'emergencyContactRelation': emergencyContactRelation,
        'emergencyContactPhone': emergencyContactPhone,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'bloodType': bloodType,
        'allergies': allergies,
        'conditions': conditions,
        'specialNeeds': specialNeeds,
        'insuranceId': insuranceId,
        'doctorNotes': doctorNotes,
        'familyHistory': familyHistory,
        'smokingStatus': smokingStatus,
        'alcoholStatus': alcoholStatus,
        'occupation': occupation,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawDob = json['birthDate'] as String?;
    final rawFam = json['familyHistory'] as List<dynamic>?;
    return UserProfile(
      fullName: json['fullName'] as String? ?? '',
      birthDate: rawDob != null ? DateTime.tryParse(rawDob) : null,
      placeOfBirth: json['placeOfBirth'] as String? ?? '',
      sex: json['sex'] as String? ?? 'Not Set',
      nationality: json['nationality'] as String? ?? '',
      civilStatus: json['civilStatus'] as String? ?? 'Single',
      address: json['address'] as String? ?? '',
      motherName: json['motherName'] as String? ?? '',
      motherContact: json['motherContact'] as String? ?? '',
      fatherName: json['fatherName'] as String? ?? '',
      fatherContact: json['fatherContact'] as String? ?? '',
      emergencyContactName: json['emergencyContactName'] as String? ?? '',
      emergencyContactRelation: json['emergencyContactRelation'] as String? ?? '',
      emergencyContactPhone: json['emergencyContactPhone'] as String? ?? '',
      heightCm: (json['heightCm'] as num?)?.toDouble() ?? 0,
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 0,
      bloodType: json['bloodType'] as String? ?? 'Unknown',
      allergies: json['allergies'] as String? ?? '',
      conditions: json['conditions'] as String? ?? '',
      specialNeeds: json['specialNeeds'] as String? ?? '',
      insuranceId: json['insuranceId'] as String? ?? '',
      doctorNotes: json['doctorNotes'] as String? ?? '',
      familyHistory: rawFam != null ? rawFam.map((e) => e.toString()).toList() : const [],
      smokingStatus: json['smokingStatus'] as String? ?? 'Never',
      alcoholStatus: json['alcoholStatus'] as String? ?? 'Never',
      occupation: json['occupation'] as String? ?? '',
    );
  }

  String buildSummaryText() {
    final buf = StringBuffer();
    buf.writeln('=== MEDICAL PROFILE (MedsTime!) ===');
    buf.writeln(
      'Name: ${fullName.isEmpty ? 'Not set' : fullName}'
      '${autoAge != null ? ' | Age: $autoAge (DOB: $birthDateFormatted)' : ''}'
      '${sex != 'Not Set' ? ' | Sex: $sex' : ''}',
    );
    final birthMeta = [
      if (placeOfBirth.isNotEmpty) 'Place of Birth: $placeOfBirth',
      if (nationality.isNotEmpty) 'Nationality: $nationality',
      if (civilStatus.isNotEmpty) 'Civil Status: $civilStatus',
    ];
    if (birthMeta.isNotEmpty) buf.writeln(birthMeta.join(' | '));
    if (address.isNotEmpty) buf.writeln('Address: $address');

    buf.writeln(
      'Blood Type: $bloodType'
      '${heightCm > 0 ? ' | Height: ${heightCm.toStringAsFixed(0)} cm' : ''}'
      '${weightKg > 0 ? ' | Weight: ${weightKg.toStringAsFixed(1)} kg' : ''}'
      '${bmi != null ? ' | BMI: $bmiFormatted ($bmiCategory)' : ''}',
    );
    if (insuranceId.isNotEmpty) buf.writeln('PhilHealth / HMO / Insurance: $insuranceId');
    if (allergies.isNotEmpty) buf.writeln('ALLERGIES: $allergies');
    if (conditions.isNotEmpty) buf.writeln('Conditions: $conditions');
    if (specialNeeds.isNotEmpty) buf.writeln('Special Medical Notes / Devices: $specialNeeds');
    if (familyHistory.isNotEmpty) buf.writeln('Family History: ${familyHistory.join(', ')}');

    final life = [
      'Smoking/Vaping: $smokingStatus',
      'Alcohol: $alcoholStatus',
      if (occupation.isNotEmpty) 'Occupation: $occupation',
    ];
    buf.writeln('Lifestyle: ${life.join(' | ')}');

    if (motherName.isNotEmpty || fatherName.isNotEmpty || emergencyContactName.isNotEmpty) {
      buf.writeln('\n--- Parents / Guardian & Emergency (ICE) ---');
      if (motherName.isNotEmpty) {
        buf.writeln('Mother: $motherName${motherContact.isNotEmpty ? ' ($motherContact)' : ''}');
      }
      if (fatherName.isNotEmpty) {
        buf.writeln('Father: $fatherName${fatherContact.isNotEmpty ? ' ($fatherContact)' : ''}');
      }
      if (emergencyContactName.isNotEmpty || emergencyContactPhone.isNotEmpty) {
        final rel = emergencyContactRelation.isNotEmpty ? ' ($emergencyContactRelation)' : '';
        buf.writeln('Emergency (ICE): $emergencyContactName$rel — $emergencyContactPhone');
      }
    }
    if (doctorNotes.isNotEmpty) buf.writeln('Primary Doctor / Hospital: $doctorNotes');
    return buf.toString().trim();
  }
}
