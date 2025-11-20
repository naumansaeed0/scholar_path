// lib/models/student_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart'; // <-- 1. IMPORT

class Student extends Equatable { // <-- 2. EXTEND EQUATABLE
  final String id;
  final String name;
  final String email;
  final String role; // always "student"
  final String? profileImageUrl;
  final String semesterId; // FK → Semester
  final List<String> classIds; // FK → Classes enrolled
  final DateTime joinedAt;
  final bool archived;

  const Student({ // <-- Add 'const' for performance
    required this.id,
    required this.name,
    required this.email,
    this.role = "student",
    this.profileImageUrl,
    required this.semesterId,
    required this.classIds,
    required this.joinedAt,
    this.archived = false,
  });

  factory Student.fromMap(Map<String, dynamic> map, String id) {
    return Student(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'student',
      profileImageUrl: map['profileImageUrl'],
      semesterId: map['semesterId'] ?? '',
      classIds: List<String>.from(map['classIds'] ?? []),
      joinedAt: (map['joinedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      archived: map['archived'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'profileImageUrl': profileImageUrl,
      'semesterId': semesterId,
      'classIds': classIds,
      'joinedAt': joinedAt,
      'archived': archived,
    };
  }

  Student copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? profileImageUrl,
    String? semesterId,
    List<String>? classIds,
    DateTime? joinedAt,
    bool? archived,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      semesterId: semesterId ?? this.semesterId,
      classIds: classIds ?? this.classIds,
      joinedAt: joinedAt ?? this.joinedAt,
      archived: archived ?? this.archived,
    );
  }

  // <-- 3. ADD PROPS
  @override
  List<Object?> get props => [
    id,
    name,
    email,
    role,
    profileImageUrl,
    semesterId,
    classIds,
    joinedAt,
    archived
  ];
}