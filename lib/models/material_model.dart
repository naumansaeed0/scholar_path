// lib/models/material_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class MaterialModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final String? fileUrl;
  final String uploadedByUserId; // uploader (teacher/admin/student)
  final String uploaderRole; // "teacher" | "admin" | "student"
  final String? classId; // when material belongs to a class (teacher scope)
  final String? ownerStudentId; // when material is private to a student
  final DateTime createdAt;
  final bool archived;
  final bool isApproved;

  const MaterialModel({ // <-- Added const
    required this.id,
    required this.title,
    required this.description,
    this.fileUrl,
    required this.uploadedByUserId,
    required this.uploaderRole,
    this.classId,
    this.ownerStudentId,
    required this.createdAt,
    this.archived = false,
    this.isApproved = false,
  });

  factory MaterialModel.fromMap(Map<String, dynamic> map, String id) {
    return MaterialModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      fileUrl: map['fileUrl'],
      uploadedByUserId: map['uploadedByUserId'] ?? '',
      uploaderRole: map['uploaderRole'] ?? 'teacher',
      classId: map['classId'],
      ownerStudentId: map['ownerStudentId'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      archived: map['archived'] ?? false,
      isApproved: map['isApproved'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'fileUrl': fileUrl,
      'uploadedByUserId': uploadedByUserId,
      'uploaderRole': uploaderRole,
      'classId': classId,
      'ownerStudentId': ownerStudentId,
      'createdAt': createdAt,
      'archived': archived,
      'isApproved': isApproved,
    };
  }

  MaterialModel copyWith({
    String? id,
    String? title,
    String? description,
    String? fileUrl,
    String? uploadedByUserId,
    String? uploaderRole,
    String? classId,
    String? ownerStudentId,
    DateTime? createdAt,
    bool? archived,
    bool? isApproved,
  }) {
    return MaterialModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      fileUrl: fileUrl ?? this.fileUrl,
      uploadedByUserId: uploadedByUserId ?? this.uploadedByUserId,
      uploaderRole: uploaderRole ?? this.uploaderRole,
      classId: classId ?? this.classId,
      ownerStudentId: ownerStudentId ?? this.ownerStudentId,
      createdAt: createdAt ?? this.createdAt,
      archived: archived ?? this.archived,
      isApproved: isApproved ?? this.isApproved,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    fileUrl,
    uploadedByUserId,
    uploaderRole,
    classId,
    ownerStudentId,
    createdAt,
    archived,
    isApproved
  ];
}