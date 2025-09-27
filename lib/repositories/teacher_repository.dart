import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/teacher_model.dart';

class TeacherRepository {
  final CollectionReference _teachers =
  FirebaseFirestore.instance.collection('teachers');

  Future<void> addTeacher(Teacher teacher) async {
    await _teachers.doc(teacher.id).set(teacher.toMap());
  }

  Future<Teacher?> getTeacherById(String id) async {
    final doc = await _teachers.doc(id).get();
    if (!doc.exists) return null;
    return Teacher.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Future<List<Teacher>> getAllTeachers() async {
    final snap = await _teachers.where('archived', isEqualTo: false).get();
    return snap.docs
        .map((doc) => Teacher.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<void> updateTeacher(Teacher teacher) async {
    await _teachers.doc(teacher.id).update(teacher.toMap());
  }

  Future<void> deleteTeacher(String id) async {
    await _teachers.doc(id).update({'archived': true});
  }
}
