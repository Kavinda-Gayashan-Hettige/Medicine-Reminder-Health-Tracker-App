class HealthRecord {
  String? id;
  String userId;
  DateTime date;
  double? bloodPressureSystolic;
  double? bloodPressureDiastolic;
  double? heartRate;
  double? bloodSugar;
  double? temperature;
  double? weight;
  String? notes;

  HealthRecord({
    this.id,
    required this.userId,
    required this.date,
    this.bloodPressureSystolic,
    this.bloodPressureDiastolic,
    this.heartRate,
    this.bloodSugar,
    this.temperature,
    this.weight,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'date': date.toIso8601String(),
      'bloodPressureSystolic': bloodPressureSystolic,
      'bloodPressureDiastolic': bloodPressureDiastolic,
      'heartRate': heartRate,
      'bloodSugar': bloodSugar,
      'temperature': temperature,
      'weight': weight,
      'notes': notes,
    };
  }

  factory HealthRecord.fromMap(String id, Map<String, dynamic> map) {
    return HealthRecord(
      id: id,
      userId: map['userId'],
      date: DateTime.parse(map['date']),
      bloodPressureSystolic: map['bloodPressureSystolic']?.toDouble(),
      bloodPressureDiastolic: map['bloodPressureDiastolic']?.toDouble(),
      heartRate: map['heartRate']?.toDouble(),
      bloodSugar: map['bloodSugar']?.toDouble(),
      temperature: map['temperature']?.toDouble(),
      weight: map['weight']?.toDouble(),
      notes: map['notes'],
    );
  }
}