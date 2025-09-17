import 'package:cloud_firestore/cloud_firestore.dart';
class Quiz {
  final String fileId;
  final String userId;
  final String driveFileId;
  final String fileName;   // ✅ added
  final DateTime? generatedAt;
  final List<Question> questions;

  Quiz({
    required this.fileId,
    required this.userId,
    required this.driveFileId,
    required this.fileName,   // ✅ added
    required this.questions,
    this.generatedAt,
  });

  factory Quiz.fromFirestore(String id, Map<String, dynamic> data) {
    return Quiz(
      fileId: id,
      userId: data['userId'] ?? '',
      driveFileId: data['driveFileId'] ?? '',
      fileName: data['fileName'] ?? 'Untitled',   // ✅
      generatedAt: (data['generatedAt'] as Timestamp?)?.toDate(),
      questions: (data['questions'] as List<dynamic>? ?? [])
          .map((q) => Question.fromJson(q as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "fileId": fileId,
      "userId": userId,
      "driveFileId": driveFileId,
      "fileName": fileName,   // ✅
      "generatedAt": FieldValue.serverTimestamp(),
      "questions": questions.map((q) => q.toJson()).toList(),
    };
  }
}

class Question {
  final String question;
  final List<String> options;
  final int answerIndex;
  final String explanation;

  Question({
    required this.question,
    required this.options,
    required this.answerIndex,
    required this.explanation,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      question: json['question'] ?? '',
      options: List<String>.from(json['options'] ?? []),
      answerIndex: json['answer_index'] ?? 0,
      explanation: json['explanation'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "question": question,
      "options": options,
      "answer_index": answerIndex,
      "explanation": explanation,
    };
  }
}
