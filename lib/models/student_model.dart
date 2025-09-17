import 'package:cloud_firestore/cloud_firestore.dart';

class Student {
  final String id;
  final String name;
  final String email;
  final String role;
  final List<String> classIds;
  final List<String> semesterIds;
  final List<String> uploadedMaterials;
  final List<String> attemptedQuizzes;
  final String? profilePictureUrl;
  final DateTime createdAt;

  Student({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'student',
    this.classIds = const [],
    this.semesterIds = const [],
    this.uploadedMaterials = const [],
    this.attemptedQuizzes = const [],
    this.profilePictureUrl,
    required this.createdAt,
  });

  factory Student.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Student.fromMap(data, doc.id);
  }

  factory Student.fromMap(Map<String, dynamic> map, String id) {
    return Student(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'student',
      classIds: List<String>.from(map['classIds'] ?? []),
      semesterIds: List<String>.from(map['semesterIds'] ?? []),
      uploadedMaterials: List<String>.from(map['uploadedMaterials'] ?? []),
      attemptedQuizzes: List<String>.from(map['attemptedQuizzes'] ?? []),
      profilePictureUrl: map['profilePictureUrl'],
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'role': role,
    'classIds': classIds,
    'semesterIds': semesterIds,
    'uploadedMaterials': uploadedMaterials,
    'attemptedQuizzes': attemptedQuizzes,
    'profilePictureUrl': profilePictureUrl,
    'createdAt': createdAt.toIso8601String(),
  };
}
