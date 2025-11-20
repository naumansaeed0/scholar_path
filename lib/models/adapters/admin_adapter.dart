// lib/models/adapters/admin_adapter.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scholar_path/models/admin_model.dart';

class AdminAdapter extends TypeAdapter<Admin> {
  @override
  final int typeId = 0; // Unique ID

  @override
  Admin read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Admin(
      id: fields[0] as String,
      name: fields[1] as String,
      email: fields[2] as String,
      role: fields[3] as String,
      profileImageUrl: fields[4] as String?,
      lastLogin: fields[5] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, Admin obj) {
    writer
      ..writeByte(6)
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
      ..write(obj.lastLogin);
  }
}