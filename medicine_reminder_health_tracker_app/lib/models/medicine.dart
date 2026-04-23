class Medicine {
  String? id;
  String userId;
  String name;
  String dosage;
  String frequency;
  DateTime startDate;
  DateTime? endDate;
  List<DateTime> reminderTimes;
  String? notes;
  bool isActive;
  DateTime createdAt;

  Medicine({
    this.id,
    required this.userId,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.startDate,
    this.endDate,
    required this.reminderTimes,
    this.notes,
    this.isActive = true,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'reminderTimes': reminderTimes.map((t) => t.toIso8601String()).toList(),
      'notes': notes,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Medicine.fromMap(String id, Map<String, dynamic> map) {
    return Medicine(
      id: id,
      userId: map['userId'],
      name: map['name'],
      dosage: map['dosage'],
      frequency: map['frequency'],
      startDate: DateTime.parse(map['startDate']),
      endDate: map['endDate'] != null ? DateTime.parse(map['endDate']) : null,
      reminderTimes: (map['reminderTimes'] as List)
          .map((t) => DateTime.parse(t))
          .toList(),
      notes: map['notes'],
      isActive: map['isActive'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}