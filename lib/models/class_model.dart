import 'package:cloud_firestore/cloud_firestore.dart';

class ClassModel {
  final String id;
  final String name;
  final String semesterId;
  final String semesterName;
  final String teacherId;
  final List<String> studentIds;
  final List<String> quizIds;

  ClassModel({
    required this.id,
    required this.name,
    required this.semesterId,
    required this.semesterName,
    required this.teacherId,
    this.studentIds = const [],
    this.quizIds = const [],
  });

  factory ClassModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ClassModel.fromMap(data, doc.id);
  }

  factory ClassModel.fromMap(Map<String, dynamic> map, String id) {
    return ClassModel(
      id: id,
      name: map['name'] ?? '',
      semesterId: map['semesterId'] ?? '',
      semesterName: map['semesterName'] ?? '',
      teacherId: map['teacherId'] ?? '',
      studentIds: List<String>.from(map['studentIds'] ?? []),
      quizIds: List<String>.from(map['quizIds'] ?? []),
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'semesterId': semesterId,
    'semesterName': semesterName,
    'teacherId': teacherId,
    'studentIds': studentIds,
    'quizIds': quizIds,
  };
}
