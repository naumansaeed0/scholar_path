// lib/models/adapters/class_model_adapter.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/models/class_model.dart';

class ClassModelAdapter extends TypeAdapter<ClassModel> {
  @override
  final int typeId = 3; // Unique ID

  @override
  ClassModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ClassModel(
      id: fields[0] as String,
      name: fields[1] as String,
      semesterId: fields[2] as String,
      teacherId: fields[3] as String,
      studentIds: (fields[4] as List).cast<String>(),
      materialIds: (fields[5] as List).cast<String>(),
      quizIds: (fields[6] as List).cast<String>(),
      createdAt: fields[7] as DateTime,
      archived: fields[8] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, ClassModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.semesterId)
      ..writeByte(3)
      ..write(obj.teacherId)
      ..writeByte(4)
      ..write(obj.studentIds)
      ..writeByte(5)
      ..write(obj.materialIds)
      ..writeByte(6)
      ..write(obj.quizIds)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.archived);
  }
}