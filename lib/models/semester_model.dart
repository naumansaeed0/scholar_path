// models/semester.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Semester {
  final String id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final List<String> classIds;
  final bool archived;

  Semester({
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
}
