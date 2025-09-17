// import 'package:cloud_firestore/cloud_firestore.dart';
//
// class UserModel {
//   final String uid;
//   final String email;
//   final String firstName;
//   final String lastName;
//   final String username;
//   final DateTime? createdAt;
//
//   UserModel({
//     required this.uid,
//     required this.email,
//     required this.firstName,
//     required this.lastName,
//     required this.username,
//     this.createdAt,
//   });
//
//   Map<String, dynamic> toMap() {
//     return {
//       'uid': uid,
//       'email': email,
//       'firstName': firstName,
//       'lastName': lastName,
//       'username': username,
//       'createdAt': createdAt,
//     };
//   }
//
//   factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
//     return UserModel(
//       uid: uid,
//       email: map['email'] ?? '',
//       firstName: map['firstName'] ?? '',
//       lastName: map['lastName'] ?? '',
//       username: map['username'] ?? '',
//       createdAt: map['createdAt'] != null
//           ? (map['createdAt'] as Timestamp).toDate()
//           : null,
//     );
//   }
// }
