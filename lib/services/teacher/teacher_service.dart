import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TeacherService {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  /// 🔹 Login Teacher with email & password
  Future<User?> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? "Login failed");
    }
  }

  /// 🔹 Logout Teacher
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// 🔹 Get current logged-in teacher profile
  Future<Map<String, dynamic>?> getCurrentTeacherProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _firestore.collection('teachers').doc(user.uid).get();
    return doc.data();
  }

  /// 🔹 Add Student under Teacher's class
  Future<void> addStudentToClass(String classId, Map<String, dynamic> studentData) async {
    await _firestore.collection('classes').doc(classId).collection('students').add(studentData);
  }

  /// 🔹 Fetch Students of a Teacher's Class
  Stream<QuerySnapshot> getStudentsByClass(String classId) {
    return _firestore.collection('classes').doc(classId).collection('students').snapshots();
  }

  /// 🔹 Remove Student
  Future<void> removeStudent(String classId, String studentId) async {
    await _firestore.collection('classes').doc(classId).collection('students').doc(studentId).delete();
  }
}
