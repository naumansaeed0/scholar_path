// lib/models/class_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class ClassModel extends Equatable {
  final String id;
  final String name;
  final String semesterId;
  final String teacherId;
  final List<String> studentIds;
  final List<String> materialIds;
  final List<String> quizIds;
  final DateTime createdAt;
  final bool archived;

  const ClassModel({ // <-- Added const
    required this.id,
    required this.name,
    required this.semesterId,
    required this.teacherId,
    required this.studentIds,
    required this.materialIds,
    required this.quizIds,
    required this.createdAt,
    this.archived = false,
  });

  factory ClassModel.fromMap(Map<String, dynamic> map, String id) {
    return ClassModel(
      id: id,
      name: map['name'] ?? '',
      semesterId: map['semesterId'] ?? '',
      teacherId: map['teacherId'] ?? '',
      studentIds: List<String>.from(map['studentIds'] ?? []),
      materialIds: List<String>.from(map['materialIds'] ?? []),
      quizIds: List<String>.from(map['quizIds'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      archived: map['archived'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'semesterId': semesterId,
      'teacherId': teacherId,
      'studentIds': studentIds,
      'materialIds': materialIds,
      'quizIds': quizIds,
      'createdAt': createdAt,
      'archived': archived,
    };
  }

  ClassModel copyWith({
    String? id,
    String? name,
    String? semesterId,
    String? teacherId,
    List<String>? studentIds,
    List<String>? materialIds,
    List<String>? quizIds,
    DateTime? createdAt,
    bool? archived,
  }) {
    return ClassModel(
      id: id ?? this.id,
      name: name ?? this.name,
      semesterId: semesterId ?? this.semesterId,
      teacherId: teacherId ?? this.teacherId,
      studentIds: studentIds ?? this.studentIds,
      materialIds: materialIds ?? this.materialIds,
      quizIds: quizIds ?? this.quizIds,
      createdAt: createdAt ?? this.createdAt,
      archived: archived ?? this.archived,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    semesterId,
    teacherId,
    studentIds,
    materialIds,
    quizIds,
    createdAt,
    archived
  ];
}