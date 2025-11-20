// lib/models/study_task_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class StudyTask extends Equatable {
  final String id;
  final String studentId;
  final String title;
  final String description;
  final DateTime dueDate;
  final int durationMinutes; // Estimated duration
  final bool isCompleted;

  const StudyTask({ // <-- Added const
    required this.id,
    required this.studentId,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.durationMinutes,
    this.isCompleted = false,
  });

  factory StudyTask.fromMap(Map<String, dynamic> map, String id) {
    return StudyTask(
      id: id,
      studentId: map['studentId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      dueDate: (map['dueDate'] as Timestamp).toDate(),
      durationMinutes: map['durationMinutes'] ?? 0,
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'title': title,
      'description': description,
      'dueDate': dueDate,
      'durationMinutes': durationMinutes,
      'isCompleted': isCompleted,
    };
  }

  StudyTask copyWith({
    String? id,
    String? studentId,
    String? title,
    String? description,
    DateTime? dueDate,
    int? durationMinutes,
    bool? isCompleted,
  }) {
    return StudyTask(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => [
    id,
    studentId,
    title,
    description,
    dueDate,
    durationMinutes,
    isCompleted
  ];
}