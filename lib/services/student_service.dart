import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/repositories/student_repository.dart';

class StudentService {
  final StudentRepository _studentRepository = StudentRepository();
  final CollectionReference _studentsCollection = FirebaseFirestore.instance.collection('students');

  /// Add a new student
  Future<void> addStudent(Student student) async {
    await _studentRepository.addStudent(student);
  }

  /// Get a student by ID
  Future<Student?> getStudentById(String id) async {
    return await _studentRepository.getStudentById(id);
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

  // Stream methods for real-time updates

  /// Stream a single student by ID
  Stream<DocumentSnapshot> getStudentStream(String id) {
    return _studentsCollection.doc(id).snapshots();
  }

  /// Stream all students
  Stream<QuerySnapshot> getAllStudentsStream() {
    return _studentsCollection.snapshots();
  }

  /// Stream students enrolled in a specific class
  Stream<QuerySnapshot> getStudentsByClassStream(String classId) {
    return _studentsCollection.where('classIds', arrayContains: classId).snapshots();
  }

  /// Stream students enrolled in a specific semester
  Stream<QuerySnapshot> getStudentsBySemesterStream(String semesterId) {
    return _studentsCollection.where('semesterId', isEqualTo: semesterId).snapshots();
  }
}
