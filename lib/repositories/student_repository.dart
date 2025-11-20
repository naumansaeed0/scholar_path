// lib/repositories/student_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/core/firebase_error_handler.dart';
import 'package:scholar_path/models/student_model.dart';

class StudentRepository {
  final CollectionReference _studentsCollection =
      FirebaseFirestore.instance.collection('students');
  final Box<Student> _studentBox = Hive.box<Student>('students');

  /// Get student by ID using a "stale-while-revalidate" strategy.
  Student? getStudentById(String id) {
    final cachedStudent = _studentBox.get(id);
    _fetchAndUpdateCache(id); // Fire-and-forget
    return cachedStudent;
  }

  /// Wraps synchronous getStudentById in a Future for use with Future.wait
  Future<Student?> getStudentByIdFuture(String id) async {
    return getStudentById(id);
  }

  /// --- ADD THIS NEW METHOD ---
  /// Fetches student from network, bypassing cache.
  Future<Student?> getStudentByIdFromNetwork(String id) async {
    try {
      final doc = await _studentsCollection.doc(id).get();
      if (doc.exists) {
        final student = Student.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        await _studentBox.put(id, student); // Update cache
        return student;
      }
      return null;
    } on FirebaseException catch (e) {
      print("❌ StudentRepository - getStudentByIdFromNetwork Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return null;
    }
  }
  // ----------------------------

  Future<void> _fetchAndUpdateCache(String id) async {
    try {
      final doc = await _studentsCollection.doc(id).get();
      if (doc.exists) {
        final student =
        Student.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        await _studentBox.put(id, student);
      }
    } on FirebaseException {
      // Don't log, just fail silently in background
    }
  }

  Future<void> addStudent(Student student) async {
    try {
      await _studentsCollection.doc(student.id).set(student.toMap());
      await _studentBox.put(student.id, student);
    } on FirebaseException catch (e) {
      print("❌ StudentRepository - addStudent Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Update student data
  Future<void> updateStudent(Student student) async {
    try {
      await _studentsCollection.doc(student.id).update(student.toMap());
      await _studentBox.put(student.id, student);
    } on FirebaseException catch (e) {
      print(
          "❌ StudentRepository - updateStudent Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  /// Delete student by ID
  Future<void> deleteStudent(String id) async {
    try {
      await _studentsCollection.doc(id).delete();
      await _studentBox.delete(id);
    } on FirebaseException catch (e) {
      print(
          "❌ StudentRepository - deleteStudent Error: ${FirebaseErrorHandler.getMessage(e.code)}");
    }
  }

  // --- QUERY METHODS (Network Only) ---

  Future<List<Student>> getAllStudents() async {
    try {
      final snapshot = await _studentsCollection.get();
      return snapshot.docs
          .map((doc) =>
              Student.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } on FirebaseException catch (e) {
      print(
          "❌ StudentRepository - getAllStudents Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }

  Future<List<Student>> getStudentsByClass(String classId) async {
    try {
      final snapshot = await _studentsCollection
          .where('classIds', arrayContains: classId)
          .get();
      return snapshot.docs
          .map((doc) =>
              Student.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } on FirebaseException catch (e) {
      print(
          "❌ StudentRepository - getStudentsByClass Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }

  Future<List<Student>> getStudentsBySemester(String semesterId) async {
    try {
      final snapshot = await _studentsCollection
          .where('semesterId', isEqualTo: semesterId)
          .get();
      return snapshot.docs
          .map((doc) =>
              Student.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } on FirebaseException catch (e) {
      print(
          "❌ StudentRepository - getStudentsBySemester Error: ${FirebaseErrorHandler.getMessage(e.code)}");
      return [];
    }
  }
}
