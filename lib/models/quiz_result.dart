// models/quiz_result.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class QuizResult {
  final String id;
  final String quizId;
  final String studentId;
  final int score;
  final DateTime attemptedAt;

  QuizResult({
    required this.id,
    required this.quizId,
    required this.studentId,
    required this.score,
    required this.attemptedAt,
  });

  factory QuizResult.fromMap(Map<String, dynamic> map, String id) {
    return QuizResult(
      id: id,
      quizId: map['quizId'] ?? '',
      studentId: map['studentId'] ?? '',
      score: map['score'] ?? 0,
      attemptedAt: (map['attemptedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'quizId': quizId,
      'studentId': studentId,
      'score': score,
      'attemptedAt': attemptedAt,
    };
  }
}
