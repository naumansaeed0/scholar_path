// lib/models/adapters/teacher_adapter.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/models/teacher_model.dart';

class TeacherAdapter extends TypeAdapter<Teacher> {
  @override
  final int typeId = 2; // Unique ID

  @override
  Teacher read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Teacher(
      id: fields[0] as String,
      name: fields[1] as String,
      email: fields[2] as String,
      role: fields[3] as String,
      profileImageUrl: fields[4] as String?,
      classIds: (fields[5] as List).cast<String>(),
      joinedAt: fields[6] as DateTime,
      archived: fields[7] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Teacher obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.email)
      ..writeByte(3)
      ..write(obj.role)
      ..writeByte(4)
      ..write(obj.profileImageUrl)
      ..writeByte(5)
      ..write(obj.classIds)
      ..writeByte(6)
      ..write(obj.joinedAt)
      ..writeByte(7)
      ..write(obj.archived);
  }
}