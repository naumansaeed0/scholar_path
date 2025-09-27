import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scholar_path/models/student_model.dart';

class StudentRepository {
  final CollectionReference _studentsCollection =
  FirebaseFirestore.instance.collection('students');

  /// Add new student
  Future<void> addStudent(Student student) async {
    await _studentsCollection.doc(student.id).set(student.toMap());
  }

  /// Get student by ID
  Future<Student?> getStudentById(String id) async {
    final doc = await _studentsCollection.doc(id).get();
    if (doc.exists) {
      return Student.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  /// Get all students
  Future<List<Student>> getAllStudents() async {
    final snapshot = await _studentsCollection.get();
    return snapshot.docs
        .map((doc) => Student.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  /// Get students enrolled in a specific class
  Future<List<Student>> getStudentsByClass(String classId) async {
    final snapshot = await _studentsCollection
        .where('classIds', arrayContains: classId)
        .get();
    return snapshot.docs
        .map((doc) => Student.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  /// Get students enrolled in a specific semester
  Future<List<Student>> getStudentsBySemester(String semesterId) async {
    final snapshot =
    await _studentsCollection.where('semesterId', isEqualTo: semesterId).get();
    return snapshot.docs
        .map((doc) => Student.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  /// Update student data
  Future<void> updateStudent(Student student) async {
    await _studentsCollection.doc(student.id).update(student.toMap());
  }

  /// Delete student by ID
  Future<void> deleteStudent(String id) async {
    await _studentsCollection.doc(id).delete();
  }
}
