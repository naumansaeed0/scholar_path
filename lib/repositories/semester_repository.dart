import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/semester_model.dart';

class SemesterRepository {
  final CollectionReference _semesters =
  FirebaseFirestore.instance.collection('semesters');

  Future<void> addSemester(Semester semester) async {
    await _semesters.doc(semester.id).set(semester.toMap());
  }

  Future<Semester?> getSemesterById(String id) async {
    final doc = await _semesters.doc(id).get();
    if (!doc.exists) return null;
    return Semester.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Future<List<Semester>> getAllSemesters() async {
    final snap = await _semesters.where('archived', isEqualTo: false).get();
    return snap.docs
        .map((doc) => Semester.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<void> updateSemester(Semester semester) async {
    await _semesters.doc(semester.id).update(semester.toMap());
  }

  Future<void> deleteSemester(String id) async {
    await _semesters.doc(id).update({'archived': true});
  }
}
