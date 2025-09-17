// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:scholar_path/models/user_model.dart';
// import 'package:scholar_path/repositories/user_repository.dart';
//
// class AuthService {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final UserRepository _userRepository = UserRepository();
//
//   // Sign up + create Firestore user profile
//   Future<User?> signUp({
//     required String email,
//     required String password,
//     required String firstName,
//     required String lastName,
//     required String username,
//   }) async {
//     try {
//       UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
//         email: email,
//         password: password,
//       );
//
//       final user = userCredential.user;
//       if (user != null) {
//         final userModel = UserModel(
//           uid: user.uid,
//           email: user.email ?? email,
//           firstName: firstName,
//           lastName: lastName,
//           username: username,
//           createdAt: DateTime.now(),
//         );
//         await _userRepository.createUserProfile(userModel);
//       }
//       return user;
//     } on FirebaseAuthException catch (e) {
//       print('❌ SignUp Error: ${e.message}');
//       return null;
//     }
//   }
//
//   Future<User?> signIn(String email, String password) async {
//     try {
//       UserCredential userCredential = await _auth.signInWithEmailAndPassword(
//         email: email,
//         password: password,
//       );
//       return userCredential.user;
//     } on FirebaseAuthException catch (e) {
//       print('❌ SignIn Error: ${e.message}');
//       return null;
//     }
//   }
//
//   Future<void> resetPassword(String email) async {
//     try {
//       await _auth.sendPasswordResetEmail(email: email);
//     } on FirebaseAuthException catch (e) {
//       print('❌ ResetPassword Error: ${e.message}');
//     }
//   }
//
//   Future<void> signOut() async {
//     await _auth.signOut();
//   }
//
//   Future<void> sendPasswordResetEmail(String email) async {
//     await _auth.sendPasswordResetEmail(email: email);
//   }
//
//   Stream<User?> get authStateChanges => _auth.authStateChanges();
// }
