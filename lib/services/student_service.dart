// lib/services/student_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/repositories/student_repository.dart';

class StudentService {
  final StudentRepository _studentRepository;
  final CollectionReference _studentsCollection =
  FirebaseFirestore.instance.collection('students');

  // Constructor for Dependency Injection
  StudentService(this._studentRepository);

  /// Add a new student
  Future<void> addStudent(Student student) async {
    await _studentRepository.addStudent(student);
  }

  /// Get a student by ID (now uses fast, synchronous cache)
  Student? getStudentById(String id) {
    return _studentRepository.getStudentById(id);
  }

  /// Wraps the synchronous getStudentById method in a Future for use with Future.wait.
  Future<Student?> getStudentByIdFuture(String id) async {
    return getStudentById(id);
  }

  /// Get all students
  Future<List<Student>> getAllStudents() async {
    return await _studentRepository.getAllStudents();
  }

  /// Get students enrolled in a specific class
  Future<List<Student>> getStudentsByClass(String classId) async {
    return await _studentRepository.getStudentsByClass(classId);
  }

  /// Get students enrolled in a specific semester
  Future<List<Student>> getStudentsBySemester(String semesterId) async {
    return await _studentRepository.getStudentsBySemester(semesterId);
  }

  /// Update student data
  Future<void> updateStudent(Student student) async {
    await _studentRepository.updateStudent(student);
  }

  /// Delete student by ID
  Future<void> deleteStudent(String id) async {
    await _studentRepository.deleteStudent(id);
  }

  // --- REFACTORED STREAM METHODS ---

  /// Stream a single student by ID (returns a typed object)
  Stream<Student?> getStudentStream(String id) {
    return _studentsCollection.doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Student.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    });
  }

  /// Stream all students (returns a typed list)
  Stream<List<Student>> getAllStudentsStream() {
    return _studentsCollection.snapshots().map((snapshot) => snapshot.docs
        .map((doc) =>
        Student.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  /// Stream students enrolled in a specific class
  Stream<List<Student>> getStudentsByClassStream(String classId) {
    return _studentsCollection
        .where('classIds', arrayContains: classId)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        Student.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  /// Stream students enrolled in a specific semester
  Stream<List<Student>> getStudentsBySemesterStream(String semesterId) {
    return _studentsCollection
        .where('semesterId', isEqualTo: semesterId)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        Student.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }
}