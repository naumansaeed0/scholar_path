// lib/models/question_model.dart

import 'package:equatable/equatable.dart';

class QuestionModel extends Equatable {
  final String id;
  final String text;
  final List<String> options;
  final int correctIndex;

  const QuestionModel({ // <-- Added const
    required this.id,
    required this.text,
    required this.options,
    required this.correctIndex,
  });

  factory QuestionModel.fromMap(Map<String, dynamic> map, String id) {
    return QuestionModel(
      id: id,
      text: map['text'] ?? '',
      options: List<String>.from(map['options'] ?? []),
      correctIndex: map['correctIndex'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'options': options,
      'correctIndex': correctIndex,
    };
  }

  @override
  List<Object?> get props => [id, text, options, correctIndex];
}