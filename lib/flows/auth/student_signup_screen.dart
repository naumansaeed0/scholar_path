// lib/flows/auth/student_signup_screen.dart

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
class StudentSignupScreen extends StatefulWidget {
  const StudentSignupScreen({super.key});

  @override
  State<StudentSignupScreen> createState() => _StudentSignupScreenState();
}

class _StudentSignupScreenState extends State<StudentSignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // --- FIX: Store the ViewModel ---
  AuthViewModel? _viewModel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // --- FIX: Initialize and add listener here ---
    if (_viewModel == null) {
      _viewModel = context.read<AuthViewModel>();
      _viewModel!.addListener(_handleViewModelChanges);
    }
  }

  void _handleViewModelChanges() {
    // --- FIX: Check if mounted BEFORE reading context ---
    if (!mounted) return;
    final viewModel = context.read<AuthViewModel>();
    if (viewModel.errorMessage != null) {
      _showErrorDialog(viewModel.errorMessage!);
      viewModel.clearError();
    }
  }

  @override
  void dispose() {
    // --- FIX: Safely remove listener from stored instance ---
    _viewModel?.removeListener(_handleViewModelChanges);
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signup(AuthViewModel viewModel) async {
    viewModel.clearError();
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    final success = await viewModel.signUpStudent(
      email: email,
      password: password,
      name: name,
    );

    // --- FIX: Check if mounted AFTER await ---
    if (!mounted) return;
    if (success) {
      context.router.replace(DashboardRoute());
    }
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
            const Text('Signup Failed'),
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
      appBar: AppBar(
        title: const Text('Create Student Account'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: colorScheme.onBackground,
      ),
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
                  Icon(
                    Icons.person_add_alt_1_outlined,
                    size: 70,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(height: AppConstants.itemSpacing),
                  Text(
                    'Student Signup',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium?.copyWith(color: colorScheme.primary),
                  ),
                  const SizedBox(height: AppConstants.smallSpacing / 2),
                  Text(
                    'Create your learning account',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppConstants.largeSpacing * 2),
                  CustomTextField(
                    controller: _nameController,
                    label: 'Full Name',
                    icon: Icons.person_outline,
                    textInputAction: TextInputAction.next,
                    validator: Validators.validateName,
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),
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
                    validator: (value) => Validators.validatePassword(value, minLen: 6),
                  ),
                  const SizedBox(height: AppConstants.largeSpacing * 1.5),
                  CustomButton(
                    text: 'Sign Up',
                    isLoading: viewModel.isLoading,
                    onPressed: viewModel.isLoading ? null : () => _signup(viewModel),
                    leadingIcon: Icons.app_registration,
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Already have an account?",
                        style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                      TextButton(
                        onPressed: viewModel.isLoading ? null : () => context.router.canPop() ? context.router.pop() : context.router.replace(const StudentLoginRoute()),
                        child: const Text("Login"),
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