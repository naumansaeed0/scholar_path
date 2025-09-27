import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/teacher_model.dart';
import '../repositories/teacher_repository.dart';

class TeacherService {
  final TeacherRepository _teacherRepository = TeacherRepository();
  final CollectionReference _teachersCollection = FirebaseFirestore.instance.collection('teachers');

  Future<void> addTeacher(Teacher teacher) async {
    await _teacherRepository.addTeacher(teacher);
  }

  Future<Teacher?> getTeacher(String id) async {
    return await _teacherRepository.getTeacherById(id);
  }

  Future<List<Teacher>> getAllTeachers() async {
    return await _teacherRepository.getAllTeachers();
  }

  Future<void> updateTeacher(Teacher teacher) async {
    await _teacherRepository.updateTeacher(teacher);
  }

  Future<void> deleteTeacher(String id) async {
    await _teacherRepository.deleteTeacher(id);
  }

  // Stream methods for real-time updates

  /// Stream a single teacher by ID
  Stream<DocumentSnapshot> getTeacherStream(String id) {
    return _teachersCollection.doc(id).snapshots();
  }

  /// Stream all teachers
  Stream<QuerySnapshot> getAllTeachersStream() {
    return _teachersCollection.where('archived', isEqualTo: false).snapshots();
  }
}
