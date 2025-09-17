import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/student_model.dart';

class StudentRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addStudent(Student student) async {
    await _db.collection('students').doc(student.id).set(student.toMap());
  }

  Future<Student?> getStudentById(String id) async {
    final doc = await _db.collection('students').doc(id).get();
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;
    return Student.fromMap(data, doc.id);
  }

  Stream<List<Student>> getAllStudents() {
    return _db.collection('students').snapshots().map(
            (snap) => snap.docs
            .map((d) => Student.fromMap(d.data(), d.id))
            .toList());
  }

  Future<void> updateStudent(String id, Map<String, dynamic> updates) async {
    await _db.collection('students').doc(id).update(updates);
  }

  Future<void> deleteStudent(String id) async {
    await _db.collection('students').doc(id).delete();
  }
}
