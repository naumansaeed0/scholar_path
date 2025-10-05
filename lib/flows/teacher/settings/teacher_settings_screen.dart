import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/teacher_service.dart';
import 'package:scholar_path/models/teacher_model.dart';

@RoutePage()
class TeacherSettingsScreen extends StatefulWidget {
  const TeacherSettingsScreen({super.key});

  @override
  State<TeacherSettingsScreen> createState() => _TeacherSettingsScreenState();
}

class _TeacherSettingsScreenState extends State<TeacherSettingsScreen> {
  final AuthService _authService = AuthService();
  final TeacherService _teacherService = TeacherService();
  
  Teacher? _teacher;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTeacherData();
  }

  Future<void> _loadTeacherData() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        final teacher = await _teacherService.getTeacher(user.uid);
        setState(() {
          _teacher = teacher;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading teacher data: $e");
      setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    await _authService.signOut();
    if (mounted) {
      context.router.replaceAll([const TeacherLoginRoute()]);
    }
  }

  Future<void> _sendPasswordResetEmail() async {
    if (_teacher?.email == null) return;
    try {
      await _authService.sendPasswordResetEmail(email: _teacher!.email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Password reset email sent"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to send reset email: ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _editProfileDialog() async {
    if (_teacher == null) return;
    final nameController = TextEditingController(text: _teacher!.name);
    final emailController = TextEditingController(text: _teacher!.email);
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: (v) => (v == null || !v.contains('@')) ? 'Valid email required' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final updated = _teacher!.copyWith(
                  name: nameController.text.trim(),
                  email: emailController.text.trim(),
                );
                try {
                  setState(() => _loading = true);
                  await _teacherService.updateTeacher(updated);
                  setState(() {
                    _teacher = updated;
                    _loading = false;
                  });
                  if (mounted) Navigator.pop(context);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profile updated'), backgroundColor: Colors.green),
                    );
                  }
                } catch (e) {
                  setState(() => _loading = false);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Update failed: ${e.toString()}'), backgroundColor: Colors.red),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      drawer: _buildDrawer(context),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.screenPadding),
              child: Column(
                children: [
                  _buildProfileCard(),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  _buildSettingsCard(),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  _buildDangerZoneCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileCard() {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.primary.withOpacity(0.2),
              child: Icon(
                Icons.person,
                size: 50,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            Text(
              _teacher?.name ?? "Teacher User",
              style: AppFonts.headlineMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.smallSpacing),
            Text(
              _teacher?.email ?? "teacher@example.com",
              style: AppFonts.bodyLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppConstants.smallSpacing),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.itemSpacing,
                vertical: AppConstants.smallSpacing,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
              ),
              child: Text(
                "TEACHER",
                style: AppFonts.bodyMedium.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCard() {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Account Settings",
              style: AppFonts.titleLarge.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            ListTile(
              leading: const Icon(Icons.person, color: AppColors.primary),
              title: const Text("Profile Information"),
              subtitle: const Text("Edit your profile details"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: _editProfileDialog,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.lock_reset, color: AppColors.primary),
              title: const Text("Reset Password"),
              subtitle: const Text("Send password reset email"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: _sendPasswordResetEmail,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.notifications, color: AppColors.primary),
              title: const Text("Notifications"),
              subtitle: const Text("Manage notification preferences"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                // TODO: Implement notifications settings
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Notifications settings coming soon")),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.class_, color: AppColors.primary),
              title: const Text("My Classes"),
              subtitle: const Text("View assigned classes"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.pop(context);
                context.router.push(const TeacherClassListRoute());
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDangerZoneCard() {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        side: BorderSide(color: Colors.red.withOpacity(0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Danger Zone",
              style: AppFonts.titleLarge.copyWith(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout", style: TextStyle(color: Colors.red)),
              subtitle: const Text("Sign out of your teacher account"),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Logout"),
                    content: const Text("Are you sure you want to logout?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _logout();
                        },
                        child: const Text("Logout", style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: AppColors.primary),
            child: Row(
              children: [
                Icon(Icons.person, size: 50, color: Colors.white),
                SizedBox(width: 12),
                Text(
                  "Teacher Panel",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard, color: AppColors.primary),
            title: const Text("Dashboard"),
            onTap: () {
              Navigator.pop(context);
              context.router.replaceAll([const TeacherDashboardRoute()]);
            },
          ),
          ListTile(
            leading: const Icon(Icons.class_, color: AppColors.primary),
            title: const Text("My Classes"),
            onTap: () {
              Navigator.pop(context);
              context.router.push(const TeacherClassListRoute());
            },
          ),
          ListTile(
            leading: const Icon(Icons.menu_book, color: AppColors.primary),
            title: const Text("Materials"),
            onTap: () {
              Navigator.pop(context);
              context.router.push(const MaterialListRoute());
            },
          ),
          ListTile(
            leading: const Icon(Icons.quiz, color: AppColors.primary),
            title: const Text("Quizzes"),
            onTap: () {
              Navigator.pop(context);
              context.router.push(const QuizListTeacherRoute());
            },
          ),
          ListTile(
            leading: const Icon(Icons.people, color: AppColors.primary),
            title: const Text("Students"),
            onTap: () {
              Navigator.pop(context);
              context.router.push(const StudentListTeacherRoute());
            },
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings, color: AppColors.primary),
            title: const Text("Settings"),
            onTap: () {
              Navigator.pop(context);
              context.router.push(const TeacherSettingsRoute());
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout", style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              _logout();
            },
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}



