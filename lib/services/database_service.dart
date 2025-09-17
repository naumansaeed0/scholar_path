// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../models/user_file.dart';
//
// class DatabaseService {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//
//   /// Save or update file metadata
//   Future<void> saveFileMetadata(UserFile file) async {
//     await _firestore.collection('files').doc(file.id).set(file.toJson());
//   }
//
//   /// Get all files uploaded by a specific user
//   Stream<List<UserFile>> getUserFiles(String userId) {
//     return _firestore
//         .collection('files')
//         .where('uploadedBy', isEqualTo: userId)
//         .orderBy('uploadedAt', descending: true)
//         .snapshots()
//         .map((snapshot) =>
//         snapshot.docs.map((doc) => UserFile.fromFirestore(doc)).toList());
//   }
//
//   /// Get single file by ID
//   Future<UserFile?> getFileById(String fileId) async {
//     final doc = await _firestore.collection('files').doc(fileId).get();
//     if (!doc.exists) return null;
//     return UserFile.fromFirestore(doc);
//   }
//
//   /// Delete file metadata
//   Future<void> deleteFileMetadata(String fileId) async {
//     await _firestore.collection('files').doc(fileId).delete();
//   }
// }
