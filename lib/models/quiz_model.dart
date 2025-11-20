// lib/models/quiz_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class QuizQuestion extends Equatable {
  final String questionText;
  final List<String> options;
  final int correctAnswerIndex;

  const QuizQuestion({ // <-- Added const
    required this.questionText,
    required this.options,
    required this.correctAnswerIndex,
  });

  factory QuizQuestion.fromMap(Map<String, dynamic> map) {
    return QuizQuestion(
      questionText: map['questionText'] ?? '',
      options: List<String>.from(map['options'] ?? []),
      correctAnswerIndex: map['correctAnswerIndex'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'questionText': questionText,
      'options': options,
      'correctAnswerIndex': correctAnswerIndex,
    };
  }

  QuizQuestion copyWith({
    String? questionText,
    List<String>? options,
    int? correctAnswerIndex,
  }) {
    return QuizQuestion(
      questionText: questionText ?? this.questionText,
      options: options ?? this.options,
      correctAnswerIndex: correctAnswerIndex ?? this.correctAnswerIndex,
    );
  }

  @override
  List<Object?> get props => [questionText, options, correctAnswerIndex];
}

class QuizModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final String createdByUserId; // who created (teacher/admin)
  final String? classId; // if set, class-scoped quiz
  final String? ownerStudentId; // if set, personal quiz private to student
  final List<QuizQuestion> questions;
  final int timeLimitMinutes;
  final DateTime createdAt;
  final bool archived;

  const QuizModel({ // <-- Added const
    required this.id,
    required this.title,
    required this.description,
    required this.createdByUserId,
    this.classId,
    this.ownerStudentId,
    required this.questions,
    this.timeLimitMinutes = 30,
    required this.createdAt,
    this.archived = false,
  });

  factory QuizModel.fromMap(Map<String, dynamic> map, String id) {
    return QuizModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      createdByUserId: map['createdByUserId'] ?? '',
      classId: map['classId'],
      ownerStudentId: map['ownerStudentId'],
      questions: (map['questions'] as List<dynamic>?)
          ?.map((q) => QuizQuestion.fromMap(q as Map<String, dynamic>))
          .toList() ??
          [],
      timeLimitMinutes: map['timeLimitMinutes'] ?? 30,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      archived: map['archived'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'createdByUserId': createdByUserId,
      'classId': classId,
      'ownerStudentId': ownerStudentId,
      'questions': questions.map((q) => q.toMap()).toList(),
      'timeLimitMinutes': timeLimitMinutes,
      'createdAt': createdAt,
      'archived': archived,
    };
  }

  QuizModel copyWith({
    String? id,
    String? title,
    String? description,
    String? createdByUserId,
    String? classId,
    String? ownerStudentId,
    List<QuizQuestion>? questions,
    int? timeLimitMinutes,
    DateTime? createdAt,
    bool? archived,
  }) {
    return QuizModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      createdByUserId: createdByUserId ?? this.createdByUserId,
      classId: classId ?? this.classId,
      ownerStudentId: ownerStudentId ?? this.ownerStudentId,
      questions: questions ?? this.questions,
      timeLimitMinutes: timeLimitMinutes ?? this.timeLimitMinutes,
      createdAt: createdAt ?? this.createdAt,
      archived: archived ?? this.archived,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    createdByUserId,
    classId,
    ownerStudentId,
    questions,
    timeLimitMinutes,
    createdAt,
    archived
  ];
}