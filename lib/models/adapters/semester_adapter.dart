// lib/models/adapters/semester_adapter.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/models/semester_model.dart';

class SemesterAdapter extends TypeAdapter<Semester> {
  @override
  final int typeId = 9; // Unique ID

  @override
  Semester read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Semester(
      id: fields[0] as String,
      name: fields[1] as String,
      startDate: fields[2] as DateTime,
      endDate: fields[3] as DateTime,
      classIds: (fields[4] as List).cast<String>(),
      archived: fields[5] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Semester obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.startDate)
      ..writeByte(3)
      ..write(obj.endDate)
      ..writeByte(4)
      ..write(obj.classIds)
      ..writeByte(5)
      ..write(obj.archived);
  }
}