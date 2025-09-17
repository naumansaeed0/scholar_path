// import 'package:auto_route/auto_route.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:scholar_path/core/app_colors.dart';
// import 'package:scholar_path/core/routes/app_router.dart';
// import 'package:scholar_path/core/validators.dart';
// import 'package:scholar_path/services/auth_service.dart';
// import 'package:scholar_path/widgets/custom_button.dart';
// import 'package:scholar_path/widgets/custom_text_field.dart';
//
// @RoutePage()
// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});
//
//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }
//
// class _LoginScreenState extends State<LoginScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final emailController = TextEditingController();
//   final passwordController = TextEditingController();
//   bool _isLoading = false;
//   final AuthService _authService = AuthService();
//
//   @override
//   void dispose() {
//     emailController.dispose();
//     passwordController.dispose();
//     super.dispose();
//   }
//
//   void _handleLogin() async {
//     if (_formKey.currentState!.validate()) {
//       setState(() {
//         _isLoading = true;
//       });
//
//       try {
//         final User? user = await _authService.signIn(
//           emailController.text.trim(),
//           passwordController.text.trim(),
//         );
//
//         if (mounted) {
//           if (user != null) {
//             context.router.replaceAll([const DashboardRoute()]);
//           } else {
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text('Login failed. Please try again.')),
//             );
//           }
//         }
//       } on FirebaseAuthException catch (e) {
//         if (mounted) {
//           String errorMessage = 'Login failed. ';
//           if (e.code == 'user-not-found') {
//             errorMessage += 'No user found for that email.';
//           } else if (e.code == 'wrong-password') {
//             errorMessage += 'Wrong password provided for that user.';
//           } else if (e.code == 'invalid-email') {
//             errorMessage += 'The email address is not valid.';
//           } else {
//             errorMessage += e.message ?? 'An unknown error occurred.';
//           }
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text(errorMessage)),
//           );
//         }
//       } catch (e) {
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('Login failed: ${e.toString()}')),
//           );
//         }
//       } finally {
//         if (mounted) {
//           setState(() {
//             _isLoading = false;
//           });
//         }
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title:
//         const Text('Login', style: TextStyle(fontWeight: FontWeight.bold)),
//         centerTitle: true,
//       ),
//       body: GestureDetector(
//         onTap: () {
//           FocusScope.of(context).unfocus();
//         },
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(24),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 Image.asset(
//                   'assets/images/scholar_path_logo.png',
//                   height: 120,
//                   fit: BoxFit.contain,
//                 ),
//                 const SizedBox(height: 32),
//                 const Text(
//                   'Welcome Back to ScholarPath!',
//                   style: TextStyle(
//                     fontSize: 26,
//                     color: AppColors.textPrimary,
//                     fontWeight: FontWeight.w800,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 const Text(
//                   'Your journey to success continues here.',
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: Colors.grey,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 40),
//                 CustomTextField(
//                   controller: emailController,
//                   keyboardType: TextInputType.emailAddress,
//                   validator: Validators.validateEmail,
//                   label: 'Email Address',
//                   hint: 'Enter your email',
//                   textInputAction: TextInputAction.next,
//                 ),
//                 const SizedBox(height: 20),
//                 CustomTextField(
//                   controller: passwordController,
//                   obscureText: true,
//                   validator: Validators.validatePassword,
//                   label: 'Password',
//                   hint: 'Enter your password',
//                   textInputAction: TextInputAction.done,
//                 ),
//                 const SizedBox(height: 12),
//                 Align(
//                   alignment: Alignment.centerRight,
//                   child: TextButton(
//                     onPressed: () {
//                       context.router.push(const ResetPasswordRoute());
//                     },
//                     child: const Text(
//                       'Forgot Password?',
//                       style: TextStyle(fontSize: 14),
//                     ),
//                   ),
//                 ),
//
//                 const SizedBox(height: 32),
//                 CustomButton(
//                   text: _isLoading ? 'Logging In...' : 'Login',
//                   onPressed: _isLoading ? null : _handleLogin,
//                 ),
//                 const SizedBox(height: 20),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Text(
//                       "Don't have an account?",
//                       style: TextStyle(fontSize: 15),
//                     ),
//                     TextButton(
//                       onPressed: () {
//                         context.router.push(const SignupRoute());
//                       },
//                       child: const Text(
//                         'Sign Up',
//                         style: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 15,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
