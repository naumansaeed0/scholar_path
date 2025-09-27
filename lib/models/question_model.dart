// models/question_model.dart

class QuestionModel {
  final String id;
  final String text;
  final List<String> options;
  final int correctIndex;

  QuestionModel({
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
}
