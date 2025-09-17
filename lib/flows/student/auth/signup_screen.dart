// import 'package:flutter/material.dart';
// import 'package:scholar_path/core/app_colors.dart';
// import 'package:scholar_path/core/routes/app_router.dart';
// import 'package:scholar_path/core/validators.dart';
// import 'package:scholar_path/widgets/custom_button.dart';
// import 'package:scholar_path/widgets/custom_text_field.dart';
// import 'package:auto_route/auto_route.dart';
// import 'package:scholar_path/services/auth_service.dart';
// import 'package:firebase_auth/firebase_auth.dart';
//
// @RoutePage()
// class SignupScreen extends StatefulWidget {
//   const SignupScreen({super.key});
//
//   @override
//   State<SignupScreen> createState() => _SignupScreenState();
// }
//
// class _SignupScreenState extends State<SignupScreen> {
//   final _formKey = GlobalKey<FormState>();
//
//   final firstNameController = TextEditingController();
//   final lastNameController = TextEditingController();
//   final usernameController = TextEditingController();
//   final emailController = TextEditingController();
//   final passwordController = TextEditingController();
//   final confirmPasswordController = TextEditingController();
//
//   bool _isLoading = false;
//   final AuthService _authService = AuthService();
//
//   @override
//   void dispose() {
//     firstNameController.dispose();
//     lastNameController.dispose();
//     usernameController.dispose();
//     emailController.dispose();
//     passwordController.dispose();
//     confirmPasswordController.dispose();
//     super.dispose();
//   }
//
//   void _handleSignUp() async {
//     if (_formKey.currentState!.validate()) {
//       setState(() => _isLoading = true);
//
//       try {
//         final User? user = await _authService.signUp(
//           email: emailController.text.trim(),
//           password: passwordController.text.trim(),
//           firstName: firstNameController.text.trim(),
//           lastName: lastNameController.text.trim(),
//           username: usernameController.text.trim(),
//         );
//
//         if (mounted) {
//           if (user != null) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(
//                 content: Text('Account created successfully!'),
//                 backgroundColor: Colors.green,
//               ),
//             );
//             context.router.replaceAll([const DashboardRoute()]);
//           } else {
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text('Sign up failed. Please try again.')),
//             );
//           }
//         }
//       } on FirebaseAuthException catch (e) {
//         if (mounted) {
//           String errorMessage = 'Sign up failed. ';
//           if (e.code == 'weak-password') {
//             errorMessage += 'The password provided is too weak.';
//           } else if (e.code == 'email-already-in-use') {
//             errorMessage += 'An account already exists for that email.';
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
//             SnackBar(content: Text('Sign up failed: ${e.toString()}')),
//           );
//         }
//       } finally {
//         if (mounted) setState(() => _isLoading = false);
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Create Your Account',
//             style: TextStyle(fontWeight: FontWeight.bold)),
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
//                 Image.asset(
//                   'assets/images/scholar_path_signup.png',
//                   height: 120,
//                   fit: BoxFit.contain,
//                 ),
//                 const SizedBox(height: 32),
//
//                 const Text(
//                   'Join ScholarPath Today!',
//                   style: TextStyle(
//                     fontSize: 26,
//                     fontWeight: FontWeight.w800,
//                     color: AppColors.textPrimary,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 12),
//                 const Text(
//                   'Unlock your potential and embark on a learning adventure.',
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: Colors.grey,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 40),
//
//                 // --- First Name ---
//                 CustomTextField(
//                   controller: firstNameController,
//                   validator: Validators.validateRequired,
//                   label: 'First Name',
//                   hint: 'Enter your first name',
//                   textInputAction: TextInputAction.next,
//                 ),
//                 const SizedBox(height: 20),
//
//                 // --- Last Name ---
//                 CustomTextField(
//                   controller: lastNameController,
//                   validator: Validators.validateRequired,
//                   label: 'Last Name',
//                   hint: 'Enter your last name',
//                   textInputAction: TextInputAction.next,
//                 ),
//                 const SizedBox(height: 20),
//
//                 // --- Username ---
//                 CustomTextField(
//                   controller: usernameController,
//                   validator: Validators.validateRequired,
//                   label: 'Username',
//                   hint: 'Choose a username',
//                   textInputAction: TextInputAction.next,
//                 ),
//                 const SizedBox(height: 20),
//
//                 // --- Email ---
//                 CustomTextField(
//                   controller: emailController,
//                   keyboardType: TextInputType.emailAddress,
//                   validator: Validators.validateEmail,
//                   label: 'Email Address',
//                   hint: 'Enter your email',
//                   textInputAction: TextInputAction.next,
//                 ),
//                 const SizedBox(height: 20),
//
//                 // --- Password ---
//                 CustomTextField(
//                   controller: passwordController,
//                   obscureText: true,
//                   validator: Validators.validatePassword,
//                   label: 'Password',
//                   hint: 'Create a strong password',
//                   textInputAction: TextInputAction.next,
//                 ),
//                 const SizedBox(height: 20),
//
//                 // --- Confirm Password ---
//                 CustomTextField(
//                   controller: confirmPasswordController,
//                   obscureText: true,
//                   validator: (value) => Validators.validateConfirmPassword(
//                     value,
//                     passwordController.text,
//                   ),
//                   label: 'Confirm Password',
//                   hint: 'Re-enter your password',
//                   textInputAction: TextInputAction.done,
//                 ),
//                 const SizedBox(height: 32),
//
//                 CustomButton(
//                   text: _isLoading ? 'Signing Up...' : 'Sign Up',
//                   onPressed: _isLoading ? null : _handleSignUp,
//                 ),
//                 const SizedBox(height: 20),
//
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Text("Already have an account?",
//                         style: TextStyle(fontSize: 15)),
//                     TextButton(
//                       onPressed: () =>
//                           context.router.push(const LoginRoute()),
//                       child: const Text(
//                         'Login',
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
