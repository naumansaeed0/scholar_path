import 'package:cloud_firestore/cloud_firestore.dart';

class Teacher {
  final String id;
  final String name;
  final String email;
  final String role;
  final List<String> classIds;
  final List<String> semesterIds;
  final List<String> createdQuizzes;
  final List<String> uploadedMaterials;
  final String? profilePictureUrl;
  final DateTime createdAt;

  Teacher({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'teacher',
    this.classIds = const [],
    this.semesterIds = const [],
    this.createdQuizzes = const [],
    this.uploadedMaterials = const [],
    this.profilePictureUrl,
    required this.createdAt,
  });

  factory Teacher.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Teacher.fromMap(data, doc.id);
  }

  factory Teacher.fromMap(Map<String, dynamic> map, String id) {
    return Teacher(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'teacher',
      classIds: List<String>.from(map['classIds'] ?? []),
      semesterIds: List<String>.from(map['semesterIds'] ?? []),
      createdQuizzes: List<String>.from(map['createdQuizzes'] ?? []),
      uploadedMaterials: List<String>.from(map['uploadedMaterials'] ?? []),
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
    'createdQuizzes': createdQuizzes,
    'uploadedMaterials': uploadedMaterials,
    'profilePictureUrl': profilePictureUrl,
    'createdAt': createdAt.toIso8601String(),
  };
}
