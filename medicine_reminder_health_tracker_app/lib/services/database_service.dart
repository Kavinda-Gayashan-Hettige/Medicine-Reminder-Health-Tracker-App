import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/medicine.dart';
import '../models/health_record.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Medicine CRUD operations
  Future<void> addMedicine(Medicine medicine) async {
    await _firestore.collection('medicines').add(medicine.toMap());
  }

  Future<void> updateMedicine(Medicine medicine) async {
    await _firestore.collection('medicines').doc(medicine.id).update(medicine.toMap());
  }

  Future<void> deleteMedicine(String medicineId) async {
    await _firestore.collection('medicines').doc(medicineId).delete();
  }

  Stream<List<Medicine>> getMedicines(String userId) {
    return _firestore
        .collection('medicines')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Medicine.fromMap(doc.id, doc.data());
          }).toList();
        });
  }

  Stream<List<Medicine>> getActiveMedicines(String userId) {
    return _firestore
        .collection('medicines')
        .where('userId', isEqualTo: userId)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Medicine.fromMap(doc.id, doc.data());
          }).toList();
        });
  }

  // Health Record CRUD operations
  Future<void> addHealthRecord(HealthRecord record) async {
    await _firestore.collection('healthRecords').add(record.toMap());
  }

  Future<void> updateHealthRecord(HealthRecord record) async {
    await _firestore.collection('healthRecords').doc(record.id).update(record.toMap());
  }

  Future<void> deleteHealthRecord(String recordId) async {
    await _firestore.collection('healthRecords').doc(recordId).delete();
  }

  Stream<List<HealthRecord>> getHealthRecords(String userId) {
    return _firestore
        .collection('healthRecords')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return HealthRecord.fromMap(doc.id, doc.data());
          }).toList();
        });
  }

  Stream<List<HealthRecord>> getHealthRecordsByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) {
    return _firestore
        .collection('healthRecords')
        .where('userId', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: startDate.toIso8601String())
        .where('date', isLessThanOrEqualTo: endDate.toIso8601String())
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return HealthRecord.fromMap(doc.id, doc.data());
          }).toList();
        });
  }
}