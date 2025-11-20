// lib/services/teacher_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/teacher_model.dart';
import 'package:scholar_path/repositories/teacher_repository.dart';

class TeacherService {
  final TeacherRepository _teacherRepository;
  final CollectionReference _teachersCollection =
  FirebaseFirestore.instance.collection('teachers');

  // Constructor for Dependency Injection
  TeacherService(this._teacherRepository);

  Future<void> addTeacher(Teacher teacher) async {
    await _teacherRepository.addTeacher(teacher);
  }

  /// Get teacher by ID (now uses fast, synchronous cache)
  Teacher? getTeacher(String id) {
    return _teacherRepository.getTeacherById(id);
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

  // --- REFACTORED STREAM METHODS ---

  /// Stream a single teacher by ID (returns a typed object)
  Stream<Teacher?> getTeacherStream(String id) {
    return _teachersCollection.doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Teacher.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    });
  }

  /// Stream all teachers (returns a typed list)
  Stream<List<Teacher>> getAllTeachersStream() {
    return _teachersCollection
        .where('archived', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        Teacher.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }
}