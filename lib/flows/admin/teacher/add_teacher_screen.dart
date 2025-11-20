// lib/flows/admin/teacher/add_teacher_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/core/validators.dart'; // Use validators
import 'package:scholar_path/services/auth_service.dart'; // Import service
import 'package:scholar_path/widgets/common/custom_button.dart';
import 'package:scholar_path/widgets/common/custom_text_field.dart';

@RoutePage()
class AddTeacherScreen extends StatefulWidget {
  const AddTeacherScreen({super.key});

  @override
  State<AddTeacherScreen> createState() => _AddTeacherScreenState();
}

class _AddTeacherScreenState extends State<AddTeacherScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _profileImageController = TextEditingController();

  bool _isSaving = false; // Renamed from _isLoading

  Future<void> _addTeacher() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    // Get AuthService from Provider
    final authService = context.read<AuthService>();

    try {
      final user = await authService.signUpTeacher(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        name: _nameController.text.trim(),
        profileImageUrl: _profileImageController.text.trim().isEmpty
            ? null
            : _profileImageController.text.trim(),
      );

      if (user != null && mounted) {
        _showFeedback("Teacher added successfully", isError: false);
        context.router.pop(); // Just pop once. The list screen will update.
      } else {
        _showFeedback("Failed to create teacher account.", isError: true);
      }
    } catch (e) {
      _showFeedback("Error creating teacher: ${e.toString()}", isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showFeedback(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Add New Teacher"),
        // Style from theme
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Card(
          elevation: theme.cardTheme.elevation,
          shape: theme.cardTheme.shape,
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.mediumSpacing),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch, // Stretch buttons
                children: [
                  // Header
                  Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.school_outlined, // Changed icon
                          size: 60,
                          color: colorScheme.primary.withOpacity(0.8),
                        ),
                        const SizedBox(height: AppConstants.mediumSpacing),
                        Text(
                          "New Teacher Account",
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: AppConstants.smallSpacing),
                        Text(
                          "This will create a new user in Firebase Authentication.",
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.largeSpacing),

                  // Full Name
                  CustomTextField(
                    controller: _nameController,
                    label: "Full Name",
                    icon: Icons.person_outline,
                    validator: Validators.validateName,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppConstants.itemSpacing),

                  // Email
                  CustomTextField(
                    controller: _emailController,
                    label: "Email Address",
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.validateEmail,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppConstants.itemSpacing),

                  // Password
                  CustomTextField(
                    controller: _passwordController,
                    label: "Temporary Password",
                    icon: Icons.lock_outline,
                    isPassword: true, // Uses built-in toggle
                    validator: (value) => Validators.validatePassword(value, minLen: 6),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppConstants.itemSpacing),

                  // Profile Image URL
                  CustomTextField(
                    controller: _profileImageController,
                    label: "Profile Image URL (Optional)",
                    icon: Icons.image_outlined,
                    validator: Validators.validateUrl, // Use URL validator
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: AppConstants.largeSpacing),

                  // Submit button
                  CustomButton(
                    text: "Add Teacher Account",
                    isLoading: _isSaving,
                    onPressed: _addTeacher,
                    leadingIcon: Icons.save_outlined,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _profileImageController.dispose();
    super.dispose();
  }
}