import 'package:cloud_firestore/cloud_firestore.dart';

class MaterialModel {
  final String id;
  final String title;
  final String description;
  final String uploadedByUserId;
  final String uploaderRole; // 'student' | 'teacher'
  final String? approvedByUserId;
  final String? approvedByUserName;
  final String status; // pending | approved | published
  final bool isInLibrary;
  final String fileUrl;
  final List<String> tags;
  final double? averageRating;
  final int ratingCount;
  final DateTime createdAt;

  MaterialModel({
    required this.id,
    required this.title,
    required this.description,
    required this.uploadedByUserId,
    required this.uploaderRole,
    this.approvedByUserId,
    this.approvedByUserName,
    this.status = 'pending',
    this.isInLibrary = false,
    required this.fileUrl,
    this.tags = const [],
    this.averageRating,
    this.ratingCount = 0,
    required this.createdAt,
  });

  factory MaterialModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return MaterialModel.fromMap(data, doc.id);
  }

  factory MaterialModel.fromMap(Map<String, dynamic> map, String id) {
    return MaterialModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      uploadedByUserId: map['uploadedByUserId'] ?? map['uploadedBy'] ?? '',
      uploaderRole: map['uploaderRole'] ?? map['uploader'] ?? 'student',
      approvedByUserId: map['approvedByUserId'],
      approvedByUserName: map['approvedByUserName'],
      status: map['status'] ?? 'pending',
      isInLibrary: map['isInLibrary'] ?? false,
      fileUrl: map['fileUrl'] ?? map['downloadUrl'] ?? '',
      tags: List<String>.from(map['tags'] ?? []),
      averageRating: map['averageRating'] != null ? (map['averageRating'] as num).toDouble() : null,
      ratingCount: map['ratingCount'] is int ? map['ratingCount'] as int : (map['ratingCount'] == null ? 0 : int.tryParse(map['ratingCount'].toString()) ?? 0),
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'uploadedByUserId': uploadedByUserId,
    'uploaderRole': uploaderRole,
    'approvedByUserId': approvedByUserId,
    'approvedByUserName': approvedByUserName,
    'status': status,
    'isInLibrary': isInLibrary,
    'fileUrl': fileUrl,
    'tags': tags,
    'averageRating': averageRating,
    'ratingCount': ratingCount,
    'createdAt': createdAt.toIso8601String(),
  };
}
