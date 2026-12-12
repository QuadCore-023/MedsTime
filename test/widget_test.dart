import 'package:flutter_test/flutter_test.dart';
import 'package:meds_time/models/user_profile.dart';
import 'package:meds_time/models/medical_record.dart';

void main() {
  test('UserProfile auto-BMI calculation', () {
    const p = UserProfile(heightCm: 170, weightKg: 65);
    expect(p.bmi, isNotNull);
    expect(p.bmiCategory, 'Normal');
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
}
