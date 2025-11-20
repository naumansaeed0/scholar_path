// lib/flows/auth/student_reset_password_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart'; // Ensure correct router import
import 'package:scholar_path/flows/auth/auth_view_model.dart'; // Import ViewModel
import 'package:scholar_path/widgets/common/custom_button.dart';
import 'package:scholar_path/widgets/common/custom_text_field.dart';
import 'package:scholar_path/core/validators.dart'; // Use Validators

@RoutePage()
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  // Listener for error messages
  void _setupErrorListener() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = context.read<AuthViewModel>();
      viewModel.addListener(_handleViewModelChanges);
      _handleViewModelChanges(); // Initial check
    });
  }

  void _handleViewModelChanges() {
    final viewModel = context.read<AuthViewModel>();
    if (viewModel.errorMessage != null && mounted) {
      _showErrorDialog(viewModel.errorMessage!);
      viewModel.clearError(); // Clear error after showing
    }
  }

  @override
  void initState() {
    super.initState();
    _setupErrorListener();
  }

  @override
  void dispose() {
    context.read<AuthViewModel>().removeListener(_handleViewModelChanges);
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSendPasswordResetEmail(AuthViewModel viewModel) async {
    viewModel.clearError();
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final success = await viewModel.sendPasswordResetEmail(email);

    if (success && mounted) {
      // Show success dialog
      await showDialog(
        context: context,
        barrierDismissible: false, // User must tap button
        builder: (context) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.check_circle_outline, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              const Text('Reset Link Sent'),
            ],
          ),
          content: Text('A password reset link has been sent to $email. Please check your inbox (and spam folder).'),
          actions: [
            TextButton(
              // Navigate back to the login screen or role selection
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                context.router.popUntilRoot(); // Go back to the start of the auth flow
                context.router.replace(const RoleSelectionRoute()); // Or specific login
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
    // Error handling is managed by the listener
  }

  void _showErrorDialog(String message) {
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error),
            const SizedBox(width: 8),
            const Text('Error'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>(); // Watch for isLoading
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar( // Add AppBar for context and back navigation
        title: const Text('Reset Password'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: colorScheme.onBackground,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.screenPadding * 1.5),
          child: ConstrainedBox( // Constrain width
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.lock_reset_outlined, // Reset icon
                    size: 70,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(height: AppConstants.itemSpacing),
                  Text(
                    'Forgot Your Password?',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium?.copyWith(color: colorScheme.primary),
                  ),
                  const SizedBox(height: AppConstants.smallSpacing),
                  Text(
                    'Enter your email address below to receive a password reset link.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppConstants.largeSpacing * 2),

                  // Email Field
                  CustomTextField(
                    controller: _emailController,
                    label: 'Email',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done, // Only one field
                    validator: Validators.validateEmail,
                  ),
                  const SizedBox(height: AppConstants.largeSpacing * 1.5),

                  // Send Reset Link Button
                  CustomButton(
                    text: 'Send Reset Link',
                    isLoading: viewModel.isLoading,
                    onPressed: viewModel.isLoading ? null : () => _handleSendPasswordResetEmail(viewModel),
                    leadingIcon: Icons.send_outlined,
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),

                  // Back to Login Button
                  CustomButton(
                    text: 'Back to Login',
                    isSecondary: true,
                    onPressed: () {
                      // Go back one step in the router history
                      if (context.router.canPop()) {
                        context.router.pop();
                      } else {
                        // Fallback if cannot pop (e.g., deep linked)
                        context.router.replace(const RoleSelectionRoute());
                      }
                    },
                    leadingIcon: Icons.arrow_back,
                  ),
                  const SizedBox(height: AppConstants.largeSpacing),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}