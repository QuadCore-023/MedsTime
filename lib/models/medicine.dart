import 'package:flutter/material.dart';

class MedicineItem {
  final String id;
  final String name;
  final String dosage;
  final String description;
  final String category;
  final int colorValue;
  final bool isPrebuilt;

  const MedicineItem({
    required this.id,
    required this.name,
    this.dosage = '1 tablet',
    this.description = '',
    this.category = 'General',
    this.colorValue = 0xFF00897B, // Teal
    this.isPrebuilt = false,
  });

  Color get color => Color(colorValue);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'dosage': dosage,
        'description': description,
        'category': category,
        'colorValue': colorValue,
        'isPrebuilt': isPrebuilt,
      };

  factory MedicineItem.fromJson(Map<String, dynamic> json) {
    return MedicineItem(
      id: json['id'] as String? ?? UniqueKey().toString(),
      name: json['name'] as String? ?? 'Medicine',
      dosage: json['dosage'] as String? ?? '1 dose',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      colorValue: json['colorValue'] as int? ?? 0xFF00897B,
      isPrebuilt: json['isPrebuilt'] as bool? ?? false,
    );
  }

  static const List<MedicineItem> defaultLibrary = [
    MedicineItem(
      id: 'pre-paracetamol',
      name: 'Paracetamol',
      dosage: '500 mg',
      description: 'Pain reliever and fever reducer.',
      category: 'Pain Relief',
      colorValue: 0xFF00897B, // Teal
      isPrebuilt: true,
    ),
    MedicineItem(
      id: 'pre-amoxicillin',
      name: 'Amoxicillin',
      dosage: '500 mg',
      description: 'Antibiotic used to treat bacterial infections.',
      category: 'Antibiotic',
      colorValue: 0xFFE53935, // Red
      isPrebuilt: true,
    ),
    MedicineItem(
      id: 'pre-ibuprofen',
      name: 'Ibuprofen',
      dosage: '400 mg',
      description: 'NSAID for pain, inflammation, and fever.',
      category: 'Pain Relief',
      colorValue: 0xFFFB8C00, // Amber/Orange
      isPrebuilt: true,
    ),
    MedicineItem(
      id: 'pre-cetirizine',
      name: 'Cetirizine',
      dosage: '10 mg',
      description: 'Antihistamine for allergies and runny nose.',
      category: 'Allergy',
      colorValue: 0xFF1E88E5, // Blue
      isPrebuilt: true,
    ),
    MedicineItem(
      id: 'pre-aspirin',
      name: 'Aspirin',
      dosage: '81 mg',
      description: 'Pain reliever and blood thinner.',
      category: 'Cardiovascular',
      colorValue: 0xFF8E24AA, // Purple
      isPrebuilt: true,
    ),
    MedicineItem(
      id: 'pre-omeprazole',
      name: 'Omeprazole',
      dosage: '20 mg',
      description: 'Reduces stomach acid for acid reflux and ulcers.',
      category: 'Gastrointestinal',
      colorValue: 0xFF43A047, // Green
      isPrebuilt: true,
    ),
    MedicineItem(
      id: 'pre-vitaminc',
      name: 'Vitamin C',
      dosage: '500 mg',
      description: 'Daily immune system booster and antioxidant.',
      category: 'Vitamins',
      colorValue: 0xFFFDD835, // Yellow
      isPrebuilt: true,
    ),
  ];
}
