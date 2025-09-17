import 'package:cloud_firestore/cloud_firestore.dart';

class Semester {
  final String id;
  final String name;
  final String startDate;
  final String endDate;
  final String status;
  final int? classCount;

  Semester({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    this.status = 'active',
    this.classCount,
  });

  factory Semester.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Semester.fromMap(data, doc.id);
  }

  factory Semester.fromMap(Map<String, dynamic> map, String id) {
    return Semester(
      id: id,
      name: map['name'] ?? '',
      startDate: map['startDate'] ?? '',
      endDate: map['endDate'] ?? '',
      status: map['status'] ?? 'active',
      classCount: map['classCount'] is int ? map['classCount'] as int : (map['classCount'] == null ? 0 : int.tryParse(map['classCount'].toString()) ?? 0),
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'startDate': startDate,
    'endDate': endDate,
    'status': status,
    'classCount': classCount ?? 0,
  };
}
