// lib/flows/auth/auth_view_model.dart

import 'package:flutter/material.dart';
import 'package:scholar_path/services/auth_service.dart'; // Import refactored AuthService

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService;

  // Constructor receives the AuthService via DI
  AuthViewModel(this._authService);

  // --- State ---
  bool _isLoading = false;
  String? _errorMessage;

  // --- Getters ---
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // --- Private State Setters ---
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  // --- Authentication Methods ---

  /// Attempts to sign in a student. Returns true on success, false on failure.
  Future<bool> signInStudent(String email, String password) async {
    _setLoading(true);
    _setError(null); // Clear previous errors
    try {
      final success = await _authService.signInStudent(email, password);
      _setLoading(false);
      if (!success) {
        _setError("Invalid student credentials."); // Specific error for UI
      }
      return success;
    } catch (e) {
      _setError(e.toString()); // Generic error
      _setLoading(false);
      return false;
    }
  }

  /// Attempts to sign in a teacher. Returns true on success, false on failure.
  Future<bool> signInTeacher(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      final success = await _authService.signInTeacher(email, password);
      _setLoading(false);
      if (!success) {
        _setError("Invalid teacher credentials.");
      }
      return success;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  /// Attempts to sign in an admin. Returns true on success, false on failure.
  Future<bool> signInAdmin(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      final success = await _authService.signInAdmin(email, password);
      _setLoading(false);
      if (!success) {
        _setError("Invalid admin credentials.");
      }
      return success;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  /// Attempts to sign up a new student. Returns true on success, false on failure.
  Future<bool> signUpStudent({
    required String email,
    required String password,
    required String name,
    String? profileImageUrl,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final user = await _authService.signUpStudent(
        email: email,
        password: password,
        name: name,
        profileImageUrl: profileImageUrl,
      );
      _setLoading(false);
      // AuthService listener handles state change, just return success/fail
      return user != null;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  /// Sends a password reset email. Returns true on success, false on failure.
  Future<bool> sendPasswordResetEmail(String email) async {
    _setLoading(true);
    _setError(null);
    try {
      await _authService.sendPasswordResetEmail(email: email);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  /// Clears any existing error message. Call when navigating away or retrying.
  void clearError() {
    if (_errorMessage != null) {
      _setError(null);
    }
  }
}