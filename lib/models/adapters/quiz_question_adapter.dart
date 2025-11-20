// lib/models/adapters/quiz_question_adapter.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/models/quiz_model.dart'; // Imports QuizQuestion

class QuizQuestionAdapter extends TypeAdapter<QuizQuestion> {
  @override
  final int typeId = 6; // Unique ID

  @override
  QuizQuestion read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return QuizQuestion(
      questionText: fields[0] as String,
      options: (fields[1] as List).cast<String>(),
      correctAnswerIndex: fields[2] as int,
    );
  }

  @override
  void write(BinaryWriter writer, QuizQuestion obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.questionText)
      ..writeByte(1)
      ..write(obj.options)
      ..writeByte(2)
      ..write(obj.correctAnswerIndex);
  }
}