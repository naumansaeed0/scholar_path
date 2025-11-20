// lib/core/validators.dart

import 'package:scholar_path/core/app_theme.dart';

class Validators {
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';

    // Use the constant from our theme file
    if (value.length > AppConstants.maxEmailLength) return 'Email too long';

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) return 'Enter a valid email';
    return null;
  }

  static String? validatePassword(String? value, {int minLen = 6}) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < minLen) return 'Minimum $minLen characters required';

    // Use the constant from our theme file
    if (value.length > AppConstants.maxPasswordLength) return 'Password too long';

    return null;
  }

  static String? validateConfirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Please confirm password';
    if (value != original) return 'Passwords do not match';
    return null;
  }

  static String? validateField(String? value, {String fieldName = 'Field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? validateRequired(String? value) => validateField(value);

  static String? validateName(String? value, {int min = 2}) {
    if (value == null || value.trim().isEmpty) return 'Name is required';
    final trimmed = value.trim();
    if (trimmed.length < min) return 'Name must be at least $min characters';

    // Use the constant from our theme file
    if (trimmed.length > AppConstants.maxNameLength) {
      return 'Name must be less than ${AppConstants.maxNameLength} characters';
    }

    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone is required';
    final phoneRegex = RegExp(r'^\+?[0-9]{7,15}$');
    if (!phoneRegex.hasMatch(value.trim())) return 'Enter a valid phone number';
    return null;
  }

  static String? validateUrl(String? value) {
    if (value == null || value.trim().isEmpty) return null; // optional
    final urlRegex = RegExp(
      r'^(https?:\/\/)?' // protocol
      r'([\da-z\.-]+)\.([a-z\.]{2,6})' // domain
      r'([\/\w \.-]*)*\/?$',
    );
    if (!urlRegex.hasMatch(value.trim())) return 'Enter a valid URL';
    return null;
  }

  static String? validateNumber(String? value, {bool allowDecimal = false}) {
    if (value == null || value.trim().isEmpty) return 'Value is required';
    final pattern = allowDecimal ? r'^\d+(\.\d+)?$' : r'^\d+$';
    final regex = RegExp(pattern);
    if (!regex.hasMatch(value.trim())) return 'Enter a valid number';
    return null;
  }
}