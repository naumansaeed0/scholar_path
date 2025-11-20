// lib/models/adapters/student_adapter.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/models/student_model.dart';

class StudentAdapter extends TypeAdapter<Student> {
  @override
  final int typeId = 1; // Unique ID

  @override
  Student read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Student(
      id: fields[0] as String,
      name: fields[1] as String,
      email: fields[2] as String,
      role: fields[3] as String,
      profileImageUrl: fields[4] as String?,
      semesterId: fields[5] as String,
      classIds: (fields[6] as List).cast<String>(),
      joinedAt: fields[7] as DateTime,
      archived: fields[8] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Student obj) {
    writer
      ..writeByte(9)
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
      ..write(obj.semesterId)
      ..writeByte(6)
      ..write(obj.classIds)
      ..writeByte(7)
      ..write(obj.joinedAt)
      ..writeByte(8)
      ..write(obj.archived);
  }
}