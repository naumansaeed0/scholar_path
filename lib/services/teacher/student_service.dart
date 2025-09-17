import 'package:cloud_firestore/cloud_firestore.dart';

/// A service class to handle all student-related data operations
/// with the Firebase Firestore database.
class StudentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Returns a stream of all student documents.
  /// This is suitable for real-time UI updates (e.g., a list screen).
  Stream<QuerySnapshot> getStudents() {
    return _firestore.collection('users').snapshots();
  }

  /// Retrieves a single student document by their ID.
  Future<DocumentSnapshot> getStudent(String studentId) {
    return _firestore.collection('users').doc(studentId).get();
  }

  /// Adds a new student document to the 'users' collection.
  Future<void> addStudent(Map<String, dynamic> studentData) {
    return _firestore.collection('users').add({
      ...studentData,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Updates an existing student document by their ID.
  Future<void> updateStudent(String studentId, Map<String, dynamic> studentData) {
    return _firestore.collection('users').doc(studentId).update({
      ...studentData,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Deletes a student document by their ID.
  Future<void> deleteStudent(String studentId) {
    return _firestore.collection('users').doc(studentId).delete();
  }
}