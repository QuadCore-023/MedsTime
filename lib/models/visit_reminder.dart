import 'package:intl/intl.dart';

class VisitReminder {
  final String id;
  final String title;
  final DateTime visitDateTime;
  final String facility;
  final String doctor;
  final String notes;
  final bool isCompleted;
  final bool isActive;

  const VisitReminder({
    required this.id,
    required this.title,
    required this.visitDateTime,
    this.facility = '',
    this.doctor = '',
    this.notes = '',
    this.isCompleted = false,
    this.isActive = true,
  });

  bool get isUpcomingSoon {
    if (isCompleted || !isActive) return false;
    final diff = visitDateTime.difference(DateTime.now());
    return diff.inHours <= 72 && diff.inHours >= -2; // Within next 3 days (or just due)
  }

  bool get isPastDue => !isCompleted && visitDateTime.isBefore(DateTime.now());

  String get formattedDateTime => DateFormat('MMM dd, yyyy • hh:mm a').format(visitDateTime);

  String get countdownLabel {
    if (isCompleted) return 'Completed ✓';
    final diff = visitDateTime.difference(DateTime.now());
    if (diff.isNegative) return 'Overdue';
    if (diff.inDays > 0) return 'In ${diff.inDays}d ${diff.inHours % 24}h';
    if (diff.inHours > 0) return 'In ${diff.inHours}h ${diff.inMinutes % 60}m';
    return diff.inMinutes <= 0 ? 'Now' : 'In ${diff.inMinutes}m';
  }

  VisitReminder copyWith({
    String? title,
    DateTime? visitDateTime,
    String? facility,
    String? doctor,
    String? notes,
    bool? isCompleted,
    bool? isActive,
  }) {
    return VisitReminder(
      id: id,
      title: title ?? this.title,
      visitDateTime: visitDateTime ?? this.visitDateTime,
      facility: facility ?? this.facility,
      doctor: doctor ?? this.doctor,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'visitDateTime': visitDateTime.toIso8601String(),
        'facility': facility,
        'doctor': doctor,
        'notes': notes,
        'isCompleted': isCompleted,
        'isActive': isActive,
      };

  factory VisitReminder.fromJson(Map<String, dynamic> json) {
    return VisitReminder(
      id: json['id'] as String? ?? 'visit-${DateTime.now().millisecondsSinceEpoch}',
      title: json['title'] as String? ?? 'Hospital / Clinic Visit',
      visitDateTime: DateTime.tryParse(json['visitDateTime'] as String? ?? '') ?? DateTime.now(),
      facility: json['facility'] as String? ?? '',
      doctor: json['doctor'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      isCompleted: json['isCompleted'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}
