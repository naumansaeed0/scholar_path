// lib/models/adapters/material_model_adapter.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/models/material_model.dart';

class MaterialModelAdapter extends TypeAdapter<MaterialModel> {
  @override
  final int typeId = 4; // Unique ID

  @override
  MaterialModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MaterialModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      fileUrl: fields[3] as String?,
      uploadedByUserId: fields[4] as String,
      uploaderRole: fields[5] as String,
      classId: fields[6] as String?,
      ownerStudentId: fields[7] as String?,
      createdAt: fields[8] as DateTime,
      archived: fields[9] as bool,
      isApproved: fields[10] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, MaterialModel obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.fileUrl)
      ..writeByte(4)
      ..write(obj.uploadedByUserId)
      ..writeByte(5)
      ..write(obj.uploaderRole)
      ..writeByte(6)
      ..write(obj.classId)
      ..writeByte(7)
      ..write(obj.ownerStudentId)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.archived)
      ..writeByte(10)
      ..write(obj.isApproved);
  }
}