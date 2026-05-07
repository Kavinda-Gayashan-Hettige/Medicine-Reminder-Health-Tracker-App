import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/medicine.dart';
import '../models/health_record.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Medicine CRUD operations
  Future<void> addMedicine(Medicine medicine) async {
    if (medicine.id == null) {
      await _firestore.collection('medicines').add(medicine.toMap());
      return;
    }

    await _firestore
        .collection('medicines')
        .doc(medicine.id)
        .set(medicine.toMap());
  }

  Future<void> updateMedicine(Medicine medicine) async {
    await _firestore
        .collection('medicines')
        .doc(medicine.id)
        .update(medicine.toMap());
  }

  Future<void> deleteMedicine(String medicineId) async {
    await _firestore.collection('medicines').doc(medicineId).delete();
  }

  Stream<List<Medicine>> getMedicines(String userId) {
    return _firestore
        .collection('medicines')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final medicines = snapshot.docs.map((doc) {
            return Medicine.fromMap(doc.id, doc.data());
          }).toList();
          medicines.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return medicines;
        });
  }

  Stream<List<Medicine>> getActiveMedicines(String userId) {
    return _firestore
        .collection('medicines')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final medicines = snapshot.docs
              .map((doc) => Medicine.fromMap(doc.id, doc.data()))
              .where((medicine) => medicine.isActive)
              .toList();
          medicines.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return medicines;
        });
  }

  // Health Record CRUD operations
  Future<void> addHealthRecord(HealthRecord record) async {
    await _firestore.collection('healthRecords').add(record.toMap());
  }

  Future<void> updateHealthRecord(HealthRecord record) async {
    await _firestore
        .collection('healthRecords')
        .doc(record.id)
        .update(record.toMap());
  }

  Future<void> deleteHealthRecord(String recordId) async {
    await _firestore.collection('healthRecords').doc(recordId).delete();
  }

  Stream<List<HealthRecord>> getHealthRecords(String userId) {
    return _firestore
        .collection('healthRecords')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final records = snapshot.docs.map((doc) {
            return HealthRecord.fromMap(doc.id, doc.data());
          }).toList();
          records.sort((a, b) => b.date.compareTo(a.date));
          return records;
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
        .snapshots()
        .map((snapshot) {
          final records = snapshot.docs
              .map((doc) => HealthRecord.fromMap(doc.id, doc.data()))
              .where((record) {
                return !record.date.isBefore(startDate) &&
                    !record.date.isAfter(endDate);
              })
              .toList();
          records.sort((a, b) => b.date.compareTo(a.date));
          return records;
        });
  }
}
