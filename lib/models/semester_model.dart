// lib/models/semester_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class Semester extends Equatable {
  final String id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final List<String> classIds;
  final bool archived;

  const Semester({ // <-- Added const
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.classIds,
    this.archived = false,
  });

  factory Semester.fromMap(Map<String, dynamic> map, String id) {
    return Semester(
      id: id,
      name: map['name'] ?? '',
      startDate: (map['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (map['endDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      classIds: List<String>.from(map['classIds'] ?? []),
      archived: map['archived'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'startDate': startDate,
      'endDate': endDate,
      'classIds': classIds,
      'archived': archived,
    };
  }

  // --- THIS IS THE FIX ---
  /// Creates a copy of this Semester but with the given fields replaced.
  Semester copyWith({
    String? id,
    String? name,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? classIds,
    bool? archived,
  }) {
    return Semester(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      classIds: classIds ?? this.classIds,
      archived: archived ?? this.archived,
    );
  }
  // -------------------------

  @override
  List<Object?> get props => [id, name, startDate, endDate, classIds, archived];
}