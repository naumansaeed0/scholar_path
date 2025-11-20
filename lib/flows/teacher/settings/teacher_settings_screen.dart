// lib/flows/teacher/settings/teacher_settings_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/core/validators.dart';
import 'package:scholar_path/flows/admin/widgets/settings_tile.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/teacher_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/teacher_service.dart';
import 'package:scholar_path/services/theme_service.dart';
import 'package:scholar_path/widgets/common/custom_text_field.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class TeacherSettingsScreen extends StatefulWidget {
  const TeacherSettingsScreen({super.key});

  @override
  State<TeacherSettingsScreen> createState() => _TeacherSettingsScreenState();
}

class _TeacherSettingsScreenState extends State<TeacherSettingsScreen> {
  Teacher? _teacher;
  bool _isLoadingData = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTeacherData();
    });
  }

  void _loadTeacherData() {
    if (!mounted) return;
    setState(() => _isLoadingData = true);

    try {
      final authService = context.read<AuthService>();
      final teacherService = context.read<TeacherService>();
      final user = authService.firebaseUser;

      if (user != null) {
        final teacher = teacherService.getTeacher(user.uid);
        if (mounted) {
          setState(() {
            _teacher = teacher;
            _isLoadingData = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoadingData = false);
      }
    } catch (e) {
      debugPrint("Error loading teacher data: $e");
      if (mounted) {
        setState(() => _isLoadingData = false);
        _showFeedback("Error loading profile: $e", isError: true);
      }
    }
  }

  Future<void> _logout() async {
    final authService = context.read<AuthService>();
    await authService.signOut();
    if (mounted) {
      context.router.replaceAll([const RoleSelectionRoute()]);
    }
  }

  Future<void> _editProfileDialog() async {
    if (_teacher == null) return;
    final nameController = TextEditingController(text: _teacher!.name);
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radiusLarge)),
              title: const Text('Edit Profile'),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomTextField(
                      controller: nameController,
                      label: 'Name',
                      icon: Icons.person_outline,
                      validator: Validators.validateName,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: TextEditingController(text: _teacher!.email),
                      label: 'Email (Cannot Edit)',
                      icon: Icons.email_outlined,
                      enabled: false,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: _isSaving ? null : () async {
                    if (!formKey.currentState!.validate()) return;

                    final updated = _teacher!.copyWith(
                      name: nameController.text.trim(),
                    );

                    setDialogState(() => _isSaving = true);

                    try {
                      final teacherService = context.read<TeacherService>();
                      await teacherService.updateTeacher(updated);

                      if (mounted) {
                        _loadTeacherData();
                        Navigator.pop(dialogContext);
                        _showFeedback('Profile updated', isError: false);
                      }
                    } catch (e) {
                      // Check if context is still valid
                      if (dialogContext.mounted) {
                        // Show error on the dialog context if possible, or scaffold
                      }
                    } finally {
                      if (formKey.currentContext != null) {
                        setDialogState(() => _isSaving = false);
                      }
                    }
                  },
                  child: _isSaving ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      drawer: const CommonDrawer(),
      backgroundColor: theme.colorScheme.background,
      body: _isLoadingData
          ? const LoadingIndicator()
          : SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildProfileCard(theme),
            const SizedBox(height: AppConstants.mediumSpacing),
            _buildSettingsSection(theme),
            const SizedBox(height: AppConstants.mediumSpacing),
            _buildDangerZoneCard(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Card(
      elevation: theme.cardTheme.elevation,
      shape: theme.cardTheme.shape,
      margin: const EdgeInsets.symmetric(horizontal: AppConstants.screenPadding / 2),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.largeSpacing),
        child: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: colorScheme.primary.withOpacity(0.1),
              child: Icon(Icons.school_outlined, size: 40, color: colorScheme.primary),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            Text(
              _teacher?.name ?? "Teacher",
              style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppConstants.smallSpacing),
            Text(
              _teacher?.email ?? "",
              style: textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppConstants.itemSpacing),
            Chip(
              label: Text("TEACHER", style: textTheme.labelMedium?.copyWith(color: colorScheme.primary)),
              backgroundColor: colorScheme.primaryContainer.withOpacity(0.3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppConstants.screenPadding, vertical: AppConstants.smallSpacing),
          child: Text(
            "Preferences",
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
        // --- DARK MODE TOGGLE ---
        Consumer<ThemeService>(
          builder: (context, themeService, _) {
            return SwitchListTile(
              secondary: Icon(themeService.isDarkMode ? Icons.dark_mode : Icons.light_mode, color: theme.colorScheme.primary),
              title: const Text("Dark Mode"),
              value: themeService.isDarkMode,
              onChanged: (val) => themeService.toggleTheme(),
            );
          },
        ),
        SettingsTile(
          icon: Icons.person_outline,
          title: "Edit Profile",
          subtitle: "Update name",
          onTap: _editProfileDialog,
        ),
        // Navigation to other sections
        SettingsTile(
          icon: Icons.notifications_outlined,
          title: "Notifications",
          onTap: () => context.router.push(const TeacherNotificationsRoute()),
        ),
      ],
    );
  }

  Widget _buildDangerZoneCard(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radius), side: BorderSide(color: theme.colorScheme.error)),
        leading: Icon(Icons.logout, color: theme.colorScheme.error),
        title: Text("Logout", style: TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.bold)),
        onTap: () {
          // ... Show confirmation dialog -> _logout()
          _logout();
        },
      ),
    );
  }
}