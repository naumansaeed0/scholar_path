import 'package:cloud_firestore/cloud_firestore.dart';

class Admin {
  final String id;
  final String name;
  final String email;
  final String role;
  final DateTime createdAt;

  Admin({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'admin',
    required this.createdAt,
  });

  factory Admin.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Admin.fromMap(data, doc.id);
  }

  factory Admin.fromMap(Map<String, dynamic> map, String id) {
    return Admin(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'admin',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'role': role,
    'createdAt': createdAt.toIso8601String(),
  };
}
