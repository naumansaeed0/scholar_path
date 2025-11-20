// lib/models/adapters/study_task_adapter.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/models/study_task_model.dart';

class StudyTaskAdapter extends TypeAdapter<StudyTask> {
  @override
  final int typeId = 10; // Unique ID

  @override
  StudyTask read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StudyTask(
      id: fields[0] as String,
      studentId: fields[1] as String,
      title: fields[2] as String,
      description: fields[3] as String,
      dueDate: fields[4] as DateTime,
      durationMinutes: fields[5] as int,
      isCompleted: fields[6] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, StudyTask obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.studentId)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.dueDate)
      ..writeByte(5)
      ..write(obj.durationMinutes)
      ..writeByte(6)
      ..write(obj.isCompleted);
  }
}