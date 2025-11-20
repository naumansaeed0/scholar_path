// lib/services/semester_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/repositories/semester_repository.dart';

class SemesterService {
  final SemesterRepository _semesterRepository;
  final CollectionReference _semestersCollection =
  FirebaseFirestore.instance.collection('semesters');

  // Constructor for Dependency Injection
  SemesterService(this._semesterRepository);

  Future<void> addSemester(Semester semester) async {
    await _semesterRepository.addSemester(semester);
  }

  /// Get semester by ID (now uses fast, synchronous cache)
  Semester? getSemester(String id) {
    return _semesterRepository.getSemesterById(id);
  }

  Future<List<Semester>> getAllSemesters() async {
    return await _semesterRepository.getAllSemesters();
  }

  Future<void> updateSemester(Semester semester) async {
    await _semesterRepository.updateSemester(semester);
  }

  Future<void> deleteSemester(String id) async {
    await _semesterRepository.deleteSemester(id);
  }

  // --- REFACTORED STREAM METHODS ---

  /// Stream a single semester by ID (returns a typed object)
  Stream<Semester?> getSemesterStream(String id) {
    return _semestersCollection.doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Semester.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    });
  }

  /// Stream all semesters (returns a typed list)
  Stream<List<Semester>> getAllSemestersStream() {
    return _semestersCollection
        .where('archived', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        Semester.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }
}