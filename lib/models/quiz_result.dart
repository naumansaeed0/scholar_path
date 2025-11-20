// lib/models/quiz_result.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class QuizResult extends Equatable {
  final String id;
  final String quizId;
  final String studentId;
  final double score; // Changed to double for percentage calculations
  final int totalQuestions; // New field
  final int correctAnswers; // New field
  final DateTime completedAt; // Renamed from attemptedAt

  const QuizResult({
    required this.id,
    required this.quizId,
    required this.studentId,
    required this.score,
    this.totalQuestions = 0, // Default to 0 to avoid breaking old data
    this.correctAnswers = 0, // Default to 0
    required this.completedAt,
  });

  factory QuizResult.fromMap(Map<String, dynamic> map, String id) {
    return QuizResult(
      id: id,
      quizId: map['quizId'] ?? '',
      studentId: map['studentId'] ?? '',
      score: (map['score'] ?? 0).toDouble(),
      totalQuestions: map['totalQuestions'] ?? 0,
      correctAnswers: map['correctAnswers'] ?? 0,
      // Handle both Timestamp (Firestore) and String (Hive/JSON)
      completedAt: map['completedAt'] is Timestamp
          ? (map['completedAt'] as Timestamp).toDate()
          : DateTime.tryParse(map['completedAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'quizId': quizId,
      'studentId': studentId,
      'score': score,
      'totalQuestions': totalQuestions,
      'correctAnswers': correctAnswers,
      'completedAt': completedAt, // Firestore converts DateTime to Timestamp automatically
    };
  }

  @override
  List<Object?> get props => [
    id,
    quizId,
    studentId,
    score,
    totalQuestions,
    correctAnswers,
    completedAt,
  ];
}