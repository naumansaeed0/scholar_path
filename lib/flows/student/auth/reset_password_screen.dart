import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/firebase_error_handler.dart';
import 'package:scholar_path/core/validators.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/widgets/custom_button.dart';
import 'package:scholar_path/widgets/custom_text_field.dart';

@RoutePage()
class sendPasswordResetEmailScreen extends StatefulWidget {
  const sendPasswordResetEmailScreen({super.key});

  @override
  State<sendPasswordResetEmailScreen> createState() => _sendPasswordResetEmailScreenState();
}

class _sendPasswordResetEmailScreenState extends State<sendPasswordResetEmailScreen> {
  final emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> _handlesendPasswordResetEmail() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await _authService.sendPasswordResetEmail(email: emailController.text.trim());

      if (mounted) {
        await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Reset Link Sent"),
            content: const Text("A password reset link has been sent to your email."),
            actions: [
              TextButton(
                onPressed: () => context.router.popUntilRoot(),
                child: const Text("Back to Login"),
              ),
            ],
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        final msg = FirebaseErrorHandler.getMessage(e.code);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    }
    finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const Icon(Icons.lock_reset, size: 100, color: AppColors.primary),
                  const SizedBox(height: 20),
                  const Text(
                    "Reset Password",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    controller: emailController,
                    label: "Email",
                    validator: Validators.validateEmail,
                  ),
                  const SizedBox(height: 30),
                  CustomButton(
                    text: _isLoading ? "Sending..." : "Send Reset Link",
                    onPressed: _isLoading ? null : _handlesendPasswordResetEmail,
                  ),
                  const SizedBox(height: 20),
                  CustomButton(
                    text: "Back to Login",
                    isSecondary: true,
                    onPressed: () => context.router.popUntilRoot(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
