// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:scholar_path/models/user_model.dart';
//
// class UserRepository {
//   final _db = FirebaseFirestore.instance;
//
//   Future<void> createUserProfile(UserModel user) async {
//     await _db.collection("approve_user").doc(user.uid).set(user.toMap());
//   }
//
//   Future<UserModel?> getUserProfile(String uid) async {
//     final doc = await _db.collection("approve_user").doc(uid).get();
//     if (doc.exists) {
//       return UserModel.fromMap(doc.data()!, doc.id);
//     }
//     return null;
//   }
//
//   Future<void> updateUserProfile(String uid, Map<String, dynamic> updates) async {
//     await _db.collection("approve_user").doc(uid).update(updates);
//   }
//
//   Future<void> deleteUserProfile(String uid) async {
//     await _db.collection("approve_user").doc(uid).delete();
//   }
// }
//
