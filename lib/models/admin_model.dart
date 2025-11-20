// lib/models/admin.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class Admin extends Equatable {
  final String id;
  final String name;
  final String email;
  final String role; // always "admin"
  final String? profileImageUrl;
  final DateTime? lastLogin;

  const Admin({ // <-- Add 'const'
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

  // <-- ADDED COPYWITH METHOD -->
  Admin copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? profileImageUrl,
    DateTime? lastLogin,
  }) {
    return Admin(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }

  @override
  List<Object?> get props =>
      [id, name, email, role, profileImageUrl, lastLogin];
}