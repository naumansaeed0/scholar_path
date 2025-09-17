import 'package:cloud_firestore/cloud_firestore.dart';

class Quiz {
  final String id;
  final String title;
  final String createdByUserId;
  final String? createdByUserName;
  final String classId;
  final String semesterId;
  final List<Map<String, dynamic>> questions;
  final String status; // draft | active | archived
  final int durationMinutes;
  final DateTime createdAt;

  Quiz({
    required this.id,
    required this.title,
    required this.createdByUserId,
    this.createdByUserName,
    required this.classId,
    required this.semesterId,
    this.questions = const [],
    this.status = 'active',
    this.durationMinutes = 30,
    required this.createdAt,
  });

  factory Quiz.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Quiz.fromMap(data, doc.id);
  }

  factory Quiz.fromMap(Map<String, dynamic> map, String id) {
    final rawQuestions = map['questions'] as List<dynamic>? ?? [];
    final parsedQuestions = rawQuestions.map<Map<String, dynamic>>((q) {
      if (q is Map<String, dynamic>) return q;
      if (q is Map) return Map<String, dynamic>.from(q);
      return <String, dynamic>{};
    }).toList();

    return Quiz(
      id: id,
      title: map['title'] ?? '',
      createdByUserId: map['createdByUserId'] ?? map['teacherId'] ?? '',
      createdByUserName: map['createdByUserName'] ?? map['teacherName'],
      classId: map['classId'] ?? '',
      semesterId: map['semesterId'] ?? '',
      questions: parsedQuestions,
      status: map['status'] ?? 'active',
      durationMinutes: (map['durationMinutes'] is int) ? map['durationMinutes'] as int : int.tryParse(map['durationMinutes']?.toString() ?? '') ?? 30,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'createdByUserId': createdByUserId,
    'createdByUserName': createdByUserName,
    'classId': classId,
    'semesterId': semesterId,
    'questions': questions,
    'status': status,
    'durationMinutes': durationMinutes,
    'createdAt': createdAt.toIso8601String(),
  };
}
