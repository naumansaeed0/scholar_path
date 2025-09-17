import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/semester_model.dart';

class SemesterRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addSemester(Semester semester) async {
    await _db.collection('semesters').doc(semester.id).set(semester.toMap());
  }

  Future<Semester?> getSemesterById(String id) async {
    final doc = await _db.collection('semesters').doc(id).get();
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;
    return Semester.fromMap(data, doc.id);
  }

  Stream<List<Semester>> getAllSemesters() {
    return _db.collection('semesters').snapshots().map(
            (snap) => snap.docs
            .map((d) => Semester.fromMap(d.data(), d.id))
            .toList());
  }

  Future<void> updateSemester(String id, Map<String, dynamic> updates) async {
    await _db.collection('semesters').doc(id).update(updates);
  }

  Future<void> deleteSemester(String id) async {
    await _db.collection('semesters').doc(id).delete();
  }
}
