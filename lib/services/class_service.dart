import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/class_model.dart';
import '../repositories/class_repository.dart';

class ClassService {
  final ClassRepository _classRepository = ClassRepository();
  final CollectionReference _classesCollection = FirebaseFirestore.instance.collection('classes');

  Future<void> addClass(ClassModel classModel) async {
    await _classRepository.addClass(classModel);
  }

  Future<ClassModel?> getClass(String id) async {
    return await _classRepository.getClassById(id);
  }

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

  // Stream methods for real-time updates

  /// Stream a single class by ID
  Stream<DocumentSnapshot> getClassStream(String id) {
    return _classesCollection.doc(id).snapshots();
  }

  /// Stream all classes
  Stream<QuerySnapshot> getAllClassesStream() {
    return _classesCollection.where('archived', isEqualTo: false).snapshots();
  }

  /// Stream classes by teacher
  Stream<QuerySnapshot> getClassesByTeacherStream(String teacherId) {
    return _classesCollection
        .where('teacherId', isEqualTo: teacherId)
        .where('archived', isEqualTo: false)
        .snapshots();
  }

  /// Stream classes by student
  Stream<QuerySnapshot> getClassesByStudentStream(String studentId) {
    return _classesCollection
        .where('studentIds', arrayContains: studentId)
        .where('archived', isEqualTo: false)
        .snapshots();
  }
}
