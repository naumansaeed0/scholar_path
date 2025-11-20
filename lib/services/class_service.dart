// lib/services/class_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/repositories/class_repository.dart';

class ClassService {
  final ClassRepository _classRepository;
  final CollectionReference _classesCollection =
  FirebaseFirestore.instance.collection('classes');

  // Constructor for Dependency Injection
  ClassService(this._classRepository);

  Future<void> addClass(ClassModel classModel) async {
    await _classRepository.addClass(classModel);
  }

  /// Get class by ID (uses fast, synchronous cache)
  ClassModel? getClass(String id) {
    return _classRepository.getClassById(id);
  }

  // --- ADD THIS NEW HELPER METHOD ---
  /// Wraps the synchronous getClass method in a Future for use with Future.wait.
  Future<ClassModel?> getClassByIdFuture(String id) async {
    // Simply calls the synchronous method.
    return getClass(id);
    // Note: The background cache update is handled by the repository's getClassById.
  }
  // ---------------------------------

  Future<List<ClassModel>> getAllClasses() async {
    return await _classRepository.getAllClasses();
  }

  Future<List<ClassModel>> getClassesByTeacher(String teacherId) async {
    return await _classRepository.getClassesByTeacher(teacherId);
  }

  Future<List<ClassModel>> getClassesByStudent(String studentId) async {
    return await _classRepository.getClassesByStudent(studentId);
  }

  Future<void> updateClass(ClassModel classModel) async {
    await _classRepository.updateClass(classModel);
  }

  Future<void> deleteClass(String id) async {
    await _classRepository.deleteClass(id);
  }

  // --- REFACTORED STREAM METHODS ---
  Stream<ClassModel?> getClassStream(String id) {
    return _classesCollection.doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return ClassModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    });
  }

  Stream<List<ClassModel>> getAllClassesStream() {
    return _classesCollection
        .where('archived', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        ClassModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  Stream<List<ClassModel>> getClassesByTeacherStream(String teacherId) {
    return _classesCollection
        .where('teacherId', isEqualTo: teacherId)
        .where('archived', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        ClassModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  Stream<List<ClassModel>> getClassesByStudentStream(String studentId) {
    return _classesCollection
        .where('studentIds', arrayContains: studentId)
        .where('archived', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        ClassModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }
}