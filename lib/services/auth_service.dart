// lib/services/auth_service.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/models/admin_model.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/models/teacher_model.dart';
import 'package:scholar_path/repositories/admin_repository.dart';
import 'package:scholar_path/repositories/student_repository.dart';
import 'package:scholar_path/repositories/teacher_repository.dart';

enum UserRole { student, teacher, admin, none }

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final AdminRepository _adminRepo;
  final StudentRepository _studentRepo;
  final TeacherRepository _teacherRepo;

  AuthService(this._adminRepo, this._studentRepo, this._teacherRepo) {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  User? _firebaseUser;
  dynamic _appUser;
  UserRole _userRole = UserRole.none;

  User? get firebaseUser => _firebaseUser;
  dynamic get appUser => _appUser;
  UserRole get userRole => _userRole;
  bool get isLoggedIn => _firebaseUser != null;

  /// --- THIS IS THE LOGIC FIX ---
  /// This listener fires on login AND signup.
  Future<void> _onAuthStateChanged(User? user) async {
    if (user == null) {
      // User signed out
      _firebaseUser = null;
      _appUser = null;
      _userRole = UserRole.none;
    } else {
      // User signed in or just signed up
      _firebaseUser = user;

      // We MUST check the network, not the cache.
      // The cache won't have the user data yet after a signup.
      if (!await _loadAppUserFromNetwork(user.uid)) {
        // If not found (even after signup), something is wrong. Sign out.
        print("❌ AuthService: User ${user.uid} authenticated but not found in any collection. Signing out.");
        await signOut();
      }
    }
    notifyListeners();
  }

  /// Fetches user role from NETWORK, bypassing cache.
  Future<bool> _loadAppUserFromNetwork(String uid) async {
    // Check repositories one by one
    Student? student = await _studentRepo.getStudentByIdFromNetwork(uid);
    if (student != null) {
      _appUser = student;
      _userRole = UserRole.student;
      return true;
    }

    Teacher? teacher = await _teacherRepo.getTeacherByIdFromNetwork(uid);
    if (teacher != null) {
      _appUser = teacher;
      _userRole = UserRole.teacher;
      return true;
    }

    Admin? admin = await _adminRepo.getAdminByIdFromNetwork(uid);
    if (admin != null) {
      _appUser = admin;
      _userRole = UserRole.admin;
      return true;
    }

    return false; // User not found in any collection
  }
  // ------------------------------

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
          profileImageUrl: profileImageUrl,
          semesterId: "",
          classIds: [],
          joinedAt: DateTime.now(),
        );
        // This await is CRITICAL. It ensures the doc is created
        // *before* _onAuthStateChanged tries to read it.
        await _studentRepo.addStudent(student);
      }
      // The _onAuthStateChanged listener will fire automatically.
      return user;
    } on FirebaseAuthException catch (e) {
      print("❌ Student SignUp Error: ${e.message}");
      rethrow; // Rethrow to let the ViewModel catch it
    }
  }

  Future<User?> signUpTeacher({
    required String email,
    required String password,
    required String name,
    String? profileImageUrl,
  }) async {
    // NOTE: This auth flow is problematic as it signs in the ADMIN as the teacher.
    // This should ideally be a cloud function.
    // For now, we just rethrow the error.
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
          profileImageUrl: profileImageUrl,
          classIds: [],
          joinedAt: DateTime.now(),
        );
        await _teacherRepo.addTeacher(teacher);
        await _auth.sendPasswordResetEmail(email: email);
      }
      return user;
    } on FirebaseAuthException catch (e) {
      print("❌ Teacher SignUp Error: ${e.message}");
      rethrow;
    }
  }

  Future<bool> signInStudent(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      // The auth listener will fire and handle the rest.
      return true;
    } on FirebaseAuthException catch (e) {
      print("❌ Student Login Error: ${e.message}");
      rethrow;
    }
  }

  Future<bool> signInTeacher(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return true;
    } on FirebaseAuthException catch (e) {
      print("❌ Teacher Login Error: ${e.message}");
      rethrow;
    }
  }

  Future<bool> signInAdmin(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return true;
    } on FirebaseAuthException catch (e) {
      print("❌ Admin Login Error: ${e.message}");
      rethrow;
    }
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      print("❌ sendPasswordResetEmail Error: ${e.message}");
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    // The auth listener will fire, clearing state.
  }
}