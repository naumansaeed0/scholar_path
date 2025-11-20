// lib/flows/auth/student_login_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/auth/auth_view_model.dart';
import 'package:scholar_path/widgets/common/custom_button.dart';
import 'package:scholar_path/widgets/common/custom_text_field.dart';
import 'package:scholar_path/core/validators.dart';

@RoutePage()
class StudentLoginScreen extends StatefulWidget {
  const StudentLoginScreen({super.key});

  @override
  State<StudentLoginScreen> createState() => _StudentLoginScreenState();
}

class _StudentLoginScreenState extends State<StudentLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  AuthViewModel? _viewModel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Initialize and add listener here, safely
    if (_viewModel == null) {
      _viewModel = context.read<AuthViewModel>();
      _viewModel!.addListener(_handleViewModelChanges);
    }
  }

  void _handleViewModelChanges() {
    // Check if mounted before accessing context
    if (!mounted) return;
    final viewModel = context.read<AuthViewModel>();
    if (viewModel.errorMessage != null) {
      _showErrorDialog(viewModel.errorMessage!);
      viewModel.clearError();
    }
  }

  @override
  void dispose() {
    // Safely remove listener from stored instance
    _viewModel?.removeListener(_handleViewModelChanges);
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login(AuthViewModel viewModel) async {
    viewModel.clearError();
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    final success = await viewModel.signInStudent(email, password);

    // Check if mounted AFTER await
    if (!mounted) return;
    if (success) {
      // Let the AuthService listener and AuthGuard handle redirection
      // We just need to navigate to the "protected" area
      context.router.replace(DashboardRoute());
    }
  }

  Future<void> _sendPasswordResetEmail(AuthViewModel viewModel) async {
    final email = _emailController.text.trim();
    if (Validators.validateEmail(email) != null) {
      _showInfoSnackBar('Please enter a valid email address.');
      return;
    }

    viewModel.clearError();
    final success = await viewModel.sendPasswordResetEmail(email);

    if (!mounted) return;
    if (success) {
      _showInfoSnackBar('Password reset email sent successfully.');
    }
  }

  void _showInfoSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.secondary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorDialog(String message) {
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radiusLarge)),
        title: Row(
          children: [
            Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error),
            const SizedBox(width: 8),
            const Text('Login Failed'),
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
    final viewModel = context.watch<AuthViewModel>();
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.screenPadding * 1.5),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppConstants.largeSpacing),
                  Icon(
                    Icons.school_outlined,
                    size: 70,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(height: AppConstants.itemSpacing),
                  Text(
                    'Student Login',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium?.copyWith(color: colorScheme.primary),
                  ),
                  const SizedBox(height: AppConstants.smallSpacing / 2),
                  Text(
                    'Sign in to continue your learning journey',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppConstants.largeSpacing * 2),
                  CustomTextField(
                    controller: _emailController,
                    label: 'Email',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: Validators.validateEmail,
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  CustomTextField(
                    controller: _passwordController,
                    label: 'Password',
                    icon: Icons.lock_outline,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    validator: Validators.validatePassword,
                  ),
                  const SizedBox(height: AppConstants.itemSpacing),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: viewModel.isLoading ? null : () => _sendPasswordResetEmail(viewModel),
                      child: const Text('Forgot Password?'),
                    ),
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  CustomButton(
                    text: 'Login',
                    isLoading: viewModel.isLoading,
                    onPressed: viewModel.isLoading ? null : () => _login(viewModel),
                    leadingIcon: Icons.login,
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  CustomButton(
                    text: 'Not a student? Go back',
                    isSecondary: true,
                    onPressed: viewModel.isLoading ? null : () {
                      context.router.replaceAll([const RoleSelectionRoute()]);
                    },
                    leadingIcon: Icons.arrow_back,
                  ),
                  const SizedBox(height: AppConstants.largeSpacing),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account?",
                        style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                      TextButton(
                        onPressed: viewModel.isLoading ? null : () => context.router.push(const StudentSignupRoute()),
                        child: const Text("Sign up"),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}