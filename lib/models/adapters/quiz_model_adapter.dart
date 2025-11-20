// lib/models/adapters/quiz_model_adapter.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/models/quiz_model.dart';

class QuizModelAdapter extends TypeAdapter<QuizModel> {
  @override
  final int typeId = 7; // Unique ID

  @override
  QuizModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return QuizModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      createdByUserId: fields[3] as String,
      classId: fields[4] as String?,
      ownerStudentId: fields[5] as String?,
      questions: (fields[6] as List).cast<QuizQuestion>(), // Uses QuizQuestionAdapter
      timeLimitMinutes: fields[7] as int,
      createdAt: fields[8] as DateTime,
      archived: fields[9] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, QuizModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.createdByUserId)
      ..writeByte(4)
      ..write(obj.classId)
      ..writeByte(5)
      ..write(obj.ownerStudentId)
      ..writeByte(6)
      ..write(obj.questions) // Uses QuizQuestionAdapter
      ..writeByte(7)
      ..write(obj.timeLimitMinutes)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.archived);
  }
}