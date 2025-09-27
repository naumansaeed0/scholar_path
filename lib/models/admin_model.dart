// models/admin.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Admin {
  final String id;
  final String name;
  final String email;
  final String role; // always "admin"
  final String? profileImageUrl;
  final DateTime? lastLogin;

  Admin({
    required this.id,
    required this.name,
    required this.email,
    this.role = "admin",
    this.profileImageUrl,
    this.lastLogin,
  });

  factory Admin.fromMap(Map<String, dynamic> map, String id) {
    return Admin(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'admin',
      profileImageUrl: map['profileImageUrl'],
      lastLogin: (map['lastLogin'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'profileImageUrl': profileImageUrl,
      'lastLogin': lastLogin,
    };
  }
}
