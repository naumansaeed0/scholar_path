// lib/models/teacher.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class Teacher extends Equatable {
  final String id;
  final String name;
  final String email;
  final String role; // always "teacher"
  final String? profileImageUrl;
  final List<String> classIds; // FK → Classes taught
  final DateTime joinedAt;
  final bool archived;

  const Teacher({ // <-- Add 'const'
    required this.id,
    required this.name,
    required this.email,
    this.role = "teacher",
    this.profileImageUrl,
    required this.classIds,
    required this.joinedAt,
    this.archived = false,
  });

  factory Teacher.fromMap(Map<String, dynamic> map, String id) {
    return Teacher(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'teacher',
      profileImageUrl: map['profileImageUrl'],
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
      'classIds': classIds,
      'joinedAt': joinedAt,
      'archived': archived,
    };
  }

  Teacher copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? profileImageUrl,
    List<String>? classIds,
    DateTime? joinedAt,
    bool? archived,
  }) {
    return Teacher(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      classIds: classIds ?? this.classIds,
      joinedAt: joinedAt ?? this.joinedAt,
      archived: archived ?? this.archived,
    );
  }

  @override
  List<Object?> get props =>
      [id, name, email, role, profileImageUrl, classIds, joinedAt, archived];
}