// import 'package:auto_route/auto_route.dart';
// import 'package:flutter/material.dart';
// import 'package:scholar_path/core/app_colors.dart';
// import 'package:scholar_path/core/validators.dart';
// import 'package:scholar_path/services/auth_service.dart';
// import 'package:scholar_path/widgets/custom_button.dart';
// import 'package:scholar_path/widgets/custom_text_field.dart';
//
// @RoutePage()
// class ResetPasswordScreen extends StatefulWidget {
//   const ResetPasswordScreen({super.key});
//
//   @override
//   State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
// }
//
// class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
//   final emailController = TextEditingController();
//   final _formKey = GlobalKey<FormState>();
//   final AuthService _authService = AuthService();
//   bool _isLoading = false;
//
//   @override
//   void dispose() {
//     emailController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _handleResetPassword() async {
//     if (_formKey.currentState!.validate()) {
//       setState(() {
//         _isLoading = true;
//       });
//
//       try {
//         await _authService.sendPasswordResetEmail(emailController.text.trim());
//
//         if (mounted) {
//           await showDialog(
//             context: context,
//             barrierDismissible: false,
//             builder: (ctx) => AlertDialog(
//               title: const Text('Reset Link Sent'),
//               content: const Text(
//                 'A password reset link has been sent to your email. Please check your inbox.',
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () {
//                     Navigator.of(ctx).pop();
//                   },
//                   child: const Text('OK'),
//                 ),
//               ],
//             ),
//           );
//
//           // ✅ Navigate back to login after dialog
//           context.router.popUntilRoot();
//         }
//       } catch (e) {
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text('Failed to send reset link: ${e.toString()}'),
//               backgroundColor: Colors.red,
//             ),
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
//         automaticallyImplyLeading: false, // ✅ removes back button
//         title: const Text(
//           'Forgot Password?',
//           style: TextStyle(fontWeight: FontWeight.bold),
//         ),
//         centerTitle: true,
//       ),
//       body: GestureDetector(
//         onTap: () => FocusScope.of(context).unfocus(),
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(24),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 const Icon(
//                   Icons.lock_reset,
//                   size: 100,
//                   color: AppColors.primary,
//                 ),
//                 const SizedBox(height: 32),
//                 const Text(
//                   'Reset Your Password',
//                   style: TextStyle(
//                     fontSize: 26,
//                     fontWeight: FontWeight.w800,
//                     color: AppColors.textPrimary,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 12),
//                 const Text(
//                   'Enter your email address below and we\'ll send you a link to reset your password.',
//                   style: TextStyle(fontSize: 16, color: Colors.grey),
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 40),
//                 CustomTextField(
//                   controller: emailController,
//                   keyboardType: TextInputType.emailAddress,
//                   validator: Validators.validateEmail,
//                   label: 'Email Address',
//                   hint: 'e.g., yourname@example.com',
//                   textInputAction: TextInputAction.done,
//                 ),
//                 const SizedBox(height: 32),
//                 CustomButton(
//                   text: _isLoading ? 'Sending Link...' : 'Send Reset Link',
//                   onPressed: _isLoading ? null : _handleResetPassword,
//                 ),
//                 const SizedBox(height: 20),
//
//                 // ✅ Back to Login button
//                 CustomButton(
//                   text: 'Back to Login',
//                   onPressed: () {
//                     context.router.popUntilRoot();
//                   },
//                   isSecondary: true, // assuming your CustomButton supports styling
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
