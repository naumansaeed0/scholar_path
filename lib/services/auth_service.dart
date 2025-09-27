// services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/models/teacher_model.dart';
import 'package:scholar_path/repositories/student_repository.dart';
import 'package:scholar_path/repositories/teacher_repository.dart';
import 'package:scholar_path/repositories/admin_repository.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final StudentRepository _studentRepo = StudentRepository();
  final TeacherRepository _teacherRepo = TeacherRepository();
  final AdminRepository _adminRepo = AdminRepository();

  // ---------------- STUDENT SIGN UP ----------------
  Future<User?> signUpStudent({
    required String email,
    required String password,
    required String name,
    String? profileImageUrl,
  }) async {
    try {
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = cred.user;
      if (user != null) {
        final student = Student(
          id: user.uid,
          name: name,
          email: email,
          role: "student",
          profileImageUrl: profileImageUrl,
          semesterId: "", // not assigned until admin enrolls
          classIds: [],
          joinedAt: DateTime.now(),
        );
        await _studentRepo.addStudent(student);
      }
      return user;
    } on FirebaseAuthException catch (e) {
      print("❌ Student SignUp Error: ${e.message}");
      return null;
    }
  }

  // ---------------- TEACHER SIGN UP (ADMIN ONLY) ----------------
  Future<User?> signUpTeacher({
    required String email,
    required String password,
    required String name,
    String? profileImageUrl,
  }) async {
    try {
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = cred.user;
      if (user != null) {
        final teacher = Teacher(
          id: user.uid,
          name: name,
          email: email,
          role: "teacher",
          profileImageUrl: profileImageUrl,
          classIds: [],
          joinedAt: DateTime.now(),
        );
        await _teacherRepo.addTeacher(teacher);

        // Optionally force teacher to reset password
        await _auth.sendPasswordResetEmail(email: email);
      }
      return user;
    } on FirebaseAuthException catch (e) {
      print("❌ Teacher SignUp Error: ${e.message}");
      return null;
    }
  }

  // ---------------- LOGIN ----------------
  Future<User?> signInStudent(String email, String password) async {
    try {
      UserCredential cred =
      await _auth.signInWithEmailAndPassword(email: email, password: password);

      final user = cred.user;
      if (user != null) {
        final student = await _studentRepo.getStudentById(user.uid);
        if (student != null && student.role == "student") return user;

        print("❌ Not found in students collection");
        await _auth.signOut();
      }
      return null;
    } on FirebaseAuthException catch (e) {
      print("❌ Student Login Error: ${e.message}");
      return null;
    }
  }

  Future<User?> signInTeacher(String email, String password) async {
    try {
      UserCredential cred =
      await _auth.signInWithEmailAndPassword(email: email, password: password);

      final user = cred.user;
      if (user != null) {
        final teacher = await _teacherRepo.getTeacherById(user.uid);
        if (teacher != null && teacher.role == "teacher") return user;

        print("❌ Not found in teachers collection");
        await _auth.signOut();
      }
      return null;
    } on FirebaseAuthException catch (e) {
      print("❌ Teacher Login Error: ${e.message}");
      return null;
    }
  }

  Future<User?> signInAdmin(String email, String password) async {
    try {
      UserCredential cred =
      await _auth.signInWithEmailAndPassword(email: email, password: password);

      final user = cred.user;
      if (user != null) {
        final admin = await _adminRepo.getAdminById(user.uid);
        if (admin != null && admin.role == "admin") return user;

        print("❌ Not found in admins collection");
        await _auth.signOut();
      }
      return null;
    } on FirebaseAuthException catch (e) {
      print("❌ Admin Login Error: ${e.message}");
      return null;
    }
  }

  // ---------------- CURRENT USER ----------------
  User? get currentUser => _auth.currentUser;

  // ---------------- PASSWORD RESET ----------------
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      print("❌ sendPasswordResetEmail Error: ${e.message}");
      rethrow;
    }
  }

  // ---------------- SIGN OUT ----------------
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ---------------- STREAM ----------------
  Stream<User?> get authStateChanges => _auth.authStateChanges();
}
