// import 'dart:io';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../models/user_file.dart';
// import '../services/google_drive_service.dart';
// import '../services/quiz_service.dart';
//
// class FileRepository {
//   final _firestore = FirebaseFirestore.instance;
//   final _driveService = GoogleDriveService();
//   final _quizService = QuizService();
//
//   /// Upload file to Google Drive + save metadata in Firestore
//   /// 🔹 Automatically triggers quiz generation
//   Future<UserFile?> uploadFile({
//     required File file,
//     required String title,
//     required String description,
//     required String type, // PDF | Word
//     required String userId,
//   }) async {
//     try {
//       // 1️⃣ Upload file to Google Drive
//       final driveFileId = await _driveService.uploadFile(file);
//       if (driveFileId == null) return null;
//
//       final downloadUrl = "https://drive.google.com/uc?id=$driveFileId";
//
//       // 2️⃣ Create Firestore document
//       final docRef = _firestore.collection('files').doc();
//       final now = DateTime.now();
//
//       final newFile = UserFile(
//         id: docRef.id,
//         name: title,
//         description: description,
//         type: type,
//         driveFileId: driveFileId,
//         downloadUrl: downloadUrl,
//         uploadedAt: now,
//         uploadedAtLocal: now,
//         uploadedBy: userId,
//       );
//
//       await docRef.set({
//         ...newFile.toJson(),
//         "uploadedAt": FieldValue.serverTimestamp(), // server authoritative
//         "uploadedAtLocal": Timestamp.fromDate(now), // fallback for instant UI
//       });
//
//       // 3️⃣ Automatically call backend to generate quiz
//       try {
//         await _quizService.generateQuiz(
//           fileId: docRef.id,
//           driveFileId: driveFileId,
//           type: type,
//           userId: userId,
//           nQuestions: 5,
//         );
//         print("✅ Quiz generation triggered for file: ${docRef.id}");
//       } catch (e) {
//         print("⚠️ Quiz generation failed: $e");
//       }
//
//       return newFile;
//     } catch (e) {
//       print("❌ Upload failed: $e");
//       return null;
//     }
//   }
//
//   /// 🔹 Get all files (real-time updates)
//   Stream<List<UserFile>> getAllFiles() {
//     return _firestore
//         .collection('files')
//         .orderBy('uploadedAtLocal', descending: true)
//         .snapshots()
//         .map((snap) =>
//         snap.docs.map((doc) => UserFile.fromFirestore(doc)).toList());
//   }
//
//   /// 🔹 Get files uploaded by a specific user
//   Stream<List<UserFile>> getUserFiles(String userId) {
//     return _firestore
//         .collection('files')
//         .where('uploadedBy', isEqualTo: userId)
//         .orderBy('uploadedAtLocal', descending: true)
//         .snapshots()
//         .map((snap) =>
//         snap.docs.map((doc) => UserFile.fromFirestore(doc)).toList());
//   }
// }
