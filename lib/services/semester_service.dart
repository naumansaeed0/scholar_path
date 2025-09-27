import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/semester_model.dart';

import '../repositories/semester_repository.dart';

class SemesterService {
  final SemesterRepository _semesterRepository = SemesterRepository();
  final CollectionReference _semestersCollection = FirebaseFirestore.instance.collection('semesters');

  Future<void> addSemester(Semester semester) async {
    await _semesterRepository.addSemester(semester);
  }

  Future<Semester?> getSemester(String id) async {
    return await _semesterRepository.getSemesterById(id);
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

  // Stream methods for real-time updates

  /// Stream a single semester by ID
  Stream<DocumentSnapshot> getSemesterStream(String id) {
    return _semestersCollection.doc(id).snapshots();
  }

  /// Stream all semesters
  Stream<QuerySnapshot> getAllSemestersStream() {
    return _semestersCollection.where('archived', isEqualTo: false).snapshots();
  }
}
