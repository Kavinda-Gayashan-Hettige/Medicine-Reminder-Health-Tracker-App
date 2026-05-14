class HealthRecord {
  String? id;
  String userId;
  DateTime date;
  double? bloodPressureSystolic;
  double? bloodPressureDiastolic;
  double? heartRate;
  double? bloodSugar;
  double? temperature;
  double? heightCm;
  double? weight;
  double? bmi;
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
    this.heightCm,
    this.weight,
    this.bmi,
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
      'heightCm': heightCm,
      'weight': weight,
      'bmi': bmi,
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
      heightCm: map['heightCm']?.toDouble(),
      weight: map['weight']?.toDouble(),
      bmi: map['bmi']?.toDouble(),
      notes: map['notes'],
    );
  }
}