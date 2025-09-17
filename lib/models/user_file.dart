// import 'package:cloud_firestore/cloud_firestore.dart';
//
// class UserFile {
//   final String id;
//   final String name;
//   final String description;
//   final String type; // e.g. PDF, Word
//   final String driveFileId;
//   final String downloadUrl;
//   final DateTime uploadedAt;      // from Firestore serverTimestamp
//   final DateTime uploadedAtLocal; // local fallback timestamp
//   final String uploadedBy;        // userId
//
//   UserFile({
//     required this.id,
//     required this.name,
//     required this.description,
//     required this.type,
//     required this.driveFileId,
//     required this.downloadUrl,
//     required this.uploadedAt,
//     required this.uploadedAtLocal,
//     required this.uploadedBy,
//   });
//
//   /// ✅ Factory to create UserFile from Firestore document
//   factory UserFile.fromFirestore(DocumentSnapshot doc) {
//     final data = doc.data() as Map<String, dynamic>;
//
//     return UserFile(
//       id: doc.id,
//       name: data['name'] ?? '',
//       description: data['description'] ?? '',
//       type: data['type'] ?? 'Unknown',
//       driveFileId: data['driveFileId'] ?? '',
//       downloadUrl: data['downloadUrl'] ?? '',
//       uploadedBy: data['uploadedBy'] ?? '',
//       uploadedAt: (data['uploadedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
//       uploadedAtLocal: (data['uploadedAtLocal'] as Timestamp?)?.toDate() ?? DateTime.now(),
//     );
//   }
//
//   /// ✅ Convert to Firestore-compatible JSON
//   Map<String, dynamic> toJson() {
//     return {
//       "name": name,
//       "description": description,
//       "type": type,
//       "driveFileId": driveFileId,
//       "downloadUrl": downloadUrl,
//       "uploadedBy": uploadedBy,
//       "uploadedAt": Timestamp.fromDate(uploadedAt),
//       "uploadedAtLocal": Timestamp.fromDate(uploadedAtLocal),
//     };
//   }
// }
