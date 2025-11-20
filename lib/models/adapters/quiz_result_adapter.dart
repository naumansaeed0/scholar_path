// lib/models/adapters/quiz_result_adapter.dart

import 'package:hive/hive.dart';
import 'package:scholar_path/models/quiz_result.dart';

class QuizResultAdapter extends TypeAdapter<QuizResult> {
  @override
  final int typeId = 8; // Ensure this matches what is in main.dart

  @override
  QuizResult read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return QuizResult(
      id: fields[0] as String,
      quizId: fields[1] as String,
      studentId: fields[2] as String,
      score: (fields[3] as num).toDouble(),
      totalQuestions: fields[4] as int? ?? 0,
      correctAnswers: fields[5] as int? ?? 0,
      completedAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, QuizResult obj) {
    writer
      ..writeByte(7) // Number of fields
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.quizId)
      ..writeByte(2)
      ..write(obj.studentId)
      ..writeByte(3)
      ..write(obj.score)
      ..writeByte(4)
      ..write(obj.totalQuestions)
      ..writeByte(5)
      ..write(obj.correctAnswers)
      ..writeByte(6)
      ..write(obj.completedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is QuizResultAdapter &&
              runtimeType == other.runtimeType &&
              typeId == other.typeId;
}