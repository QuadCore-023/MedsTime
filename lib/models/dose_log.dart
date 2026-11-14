enum DoseAction {
  taken,
  skipped,
  snoozed,
}

class DoseLog {
  final String id;
  final String reminderId;
  final String medicineName;
  final String dosage;
  final DoseAction action;
  final DateTime timestamp;
  final String note;

  const DoseLog({
    required this.id,
    required this.reminderId,
    required this.medicineName,
    required this.dosage,
    required this.action,
    required this.timestamp,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'reminderId': reminderId,
        'medicineName': medicineName,
        'dosage': dosage,
        'action': action.name,
        'timestamp': timestamp.toIso8601String(),
        'note': note,
      };

  factory DoseLog.fromJson(Map<String, dynamic> json) {
    DoseAction parsedAction = DoseAction.taken;
    if (json['action'] == 'skipped') parsedAction = DoseAction.skipped;
    if (json['action'] == 'snoozed') parsedAction = DoseAction.snoozed;

    return DoseLog(
      id: json['id'] as String,
      reminderId: json['reminderId'] as String,
      medicineName: json['medicineName'] as String,
      dosage: json['dosage'] as String? ?? '1 dose',
      action: parsedAction,
      timestamp: DateTime.parse(json['timestamp'] as String),
      note: json['note'] as String? ?? '',
    );
  }
}
