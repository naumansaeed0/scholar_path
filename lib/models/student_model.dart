// models/student.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Student {
  final String id;
  final String name;
  final String email;
  final String role; // always "student"
  final String? profileImageUrl;
  final String semesterId; // FK → Semester
  final List<String> classIds; // FK → Classes enrolled
  final DateTime joinedAt;
  final bool archived;

  Student({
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

  // ✅ Added copyWith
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
}
