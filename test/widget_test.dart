import 'package:flutter_test/flutter_test.dart';
import 'package:meds_time/models/user_profile.dart';
import 'package:meds_time/models/medical_record.dart';
import 'package:meds_time/models/visit_reminder.dart';

void main() {
  test('UserProfile auto-BMI and auto-Age calculation', () {
    final now = DateTime.now();
    final dob = DateTime(now.year - 23, now.month, now.day);
    final p = UserProfile(heightCm: 170, weightKg: 65, birthDate: dob);
    expect(p.bmi, isNotNull);
    expect(p.bmiCategory, 'Normal');
    expect(p.autoAge, 23);
  });

  test('MedicalRecord active cooldown status', () {
    final rec = MedicalRecord(
      id: 'test-1',
      title: 'Anti-Tetanus',
      category: MedicalRecordCategory.vaccineCooldown,
      dateTaken: DateTime.now(),
      durationDays: 1825,
      strictCooldown: true,
    );
    expect(rec.isActiveCooldown, isTrue);
    expect(rec.isExpired, isFalse);
  });

  test('VisitReminder upcoming soon check', () {
    final visit = VisitReminder(
      id: 'visit-1',
      title: 'Follow-up Checkup',
      visitDateTime: DateTime.now().add(const Duration(hours: 24)),
      facility: 'City Hospital',
      doctor: 'Santos',
    );
    expect(visit.isUpcomingSoon, isTrue);
    expect(visit.isPastDue, isFalse);
  });
}
