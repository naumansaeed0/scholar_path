import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/teacher_model.dart';

class TeacherRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addTeacher(Teacher teacher) async {
    await _db.collection('teachers').doc(teacher.id).set(teacher.toMap());
  }

  Future<Teacher?> getTeacherById(String id) async {
    final doc = await _db.collection('teachers').doc(id).get();
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;
    return Teacher.fromMap(data, doc.id);
  }

  Stream<List<Teacher>> getAllTeachers() {
    return _db.collection('teachers').snapshots().map(
            (snap) => snap.docs
            .map((d) => Teacher.fromMap(d.data(), d.id))
            .toList());
  }

  Future<void> updateTeacher(String id, Map<String, dynamic> updates) async {
    await _db.collection('teachers').doc(id).update(updates);
  }

  Future<void> deleteTeacher(String id) async {
    await _db.collection('teachers').doc(id).delete();
  }
}
