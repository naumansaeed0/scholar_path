import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/services/auth_service.dart';

enum UserRole {
  admin,
  teacher,
  student,
}

class CommonDrawer extends StatelessWidget {
  final UserRole userRole;
  final String? userName;
  final String? userEmail;

  const CommonDrawer({
    super.key,
    required this.userRole,
    this.userName,
    this.userEmail,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          _buildDrawerHeader(),
          Expanded(
            child: ListView(
              children: _buildMenuItems(context),
            ),
          ),
          _buildLogoutButton(context),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader() {
    String title;
    IconData icon;
    
    switch (userRole) {
      case UserRole.admin:
        title = "Admin Panel";
        icon = Icons.admin_panel_settings;
        break;
      case UserRole.teacher:
        title = "Teacher Panel";
        icon = Icons.person;
        break;
      case UserRole.student:
        title = "Student Panel";
        icon = Icons.person;
        break;
    }

    return DrawerHeader(
      decoration: const BoxDecoration(color: AppColors.primary),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 50, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          if (userName != null) ...[
            const SizedBox(height: 8),
            Text(
              userName!,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (userEmail != null) ...[
            const SizedBox(height: 4),
            Text(
              userEmail!,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white70,
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildMenuItems(BuildContext context) {
    switch (userRole) {
      case UserRole.admin:
        return _buildAdminMenuItems(context);
      case UserRole.teacher:
        return _buildTeacherMenuItems(context);
      case UserRole.student:
        return _buildStudentMenuItems(context);
    }
  }

  List<Widget> _buildAdminMenuItems(BuildContext context) {
    return [
      _buildMenuItem(
        icon: Icons.dashboard,
        title: "Dashboard",
        onTap: () {
          Navigator.pop(context);
          context.router.replaceAll([const AdminDashboardRoute()]);
        },
      ),
      _buildMenuItem(
        icon: Icons.people,
        title: "Students",
        onTap: () {
          Navigator.pop(context);
          context.router.push(const StudentListRoute());
        },
      ),
      _buildMenuItem(
        icon: Icons.person,
        title: "Teachers",
        onTap: () {
          Navigator.pop(context);
          context.router.push(const TeacherListRoute());
        },
      ),
      _buildMenuItem(
        icon: Icons.class_,
        title: "Classes",
        onTap: () {
          Navigator.pop(context);
          context.router.push(const ClassListRoute());
        },
      ),
      _buildMenuItem(
        icon: Icons.school,
        title: "Semesters",
        onTap: () {
          Navigator.pop(context);
          context.router.push(const SemesterListRoute());
        },
      ),
      const Divider(),
      _buildMenuItem(
        icon: Icons.settings,
        title: "Settings",
        onTap: () {
          Navigator.pop(context);
          context.router.push(const AdminSettingsRoute());
        },
      ),
    ];
  }

  List<Widget> _buildTeacherMenuItems(BuildContext context) {
    return [
      _buildMenuItem(
        icon: Icons.dashboard,
        title: "Dashboard",
        onTap: () {
          Navigator.pop(context);
          context.router.replaceAll([const TeacherDashboardRoute()]);
        },
      ),
      _buildMenuItem(
        icon: Icons.class_,
        title: "My Classes",
        onTap: () {
          Navigator.pop(context);
          context.router.push(const TeacherClassListRoute());
        },
      ),
      _buildMenuItem(
        icon: Icons.menu_book,
        title: "Materials",
        onTap: () {
          Navigator.pop(context);
          context.router.push(const MaterialListRoute());
        },
      ),
      _buildMenuItem(
        icon: Icons.quiz,
        title: "Quizzes",
        onTap: () {
          Navigator.pop(context);
          context.router.push(const QuizListTeacherRoute());
        },
      ),
      _buildMenuItem(
        icon: Icons.people,
        title: "Students",
        onTap: () {
          Navigator.pop(context);
          context.router.push(const StudentListTeacherRoute());
        },
      ),
      const Divider(),
      _buildMenuItem(
        icon: Icons.settings,
        title: "Settings",
        onTap: () {
          Navigator.pop(context);
          context.router.push(const TeacherSettingsRoute());
        },
      ),
    ];
  }

  List<Widget> _buildStudentMenuItems(BuildContext context) {
    return [
      _buildMenuItem(
        icon: Icons.dashboard,
        title: "Dashboard",
        onTap: () {
          Navigator.pop(context);
          context.router.replaceAll([DashboardRoute()]);
        },
      ),
      _buildMenuItem(
        icon: Icons.class_,
        title: "My Classes",
        onTap: () {
          Navigator.pop(context);
          context.router.push(const StudentClassListRoute());
        },
      ),
      _buildMenuItem(
        icon: Icons.menu_book,
        title: "Materials",
        onTap: () {
          Navigator.pop(context);
          context.router.push(const StudentMaterialListRoute());
        },
      ),
      _buildMenuItem(
        icon: Icons.quiz,
        title: "Quizzes",
        onTap: () {
          Navigator.pop(context);
          context.router.push(const StudentQuizListRoute());
        },
      ),
      _buildMenuItem(
        icon: Icons.person,
        title: "Profile",
        onTap: () {
          Navigator.pop(context);
          context.router.replaceAll([DashboardRoute(initialIndex: 3)]);
        },
      ),
      const Divider(),
      _buildMenuItem(
        icon: Icons.settings,
        title: "Settings",
        onTap: () {
          Navigator.pop(context);
          context.router.replaceAll([DashboardRoute(initialIndex: 3)]);
        },
      ),
    ];
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      onTap: onTap,
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Column(
      children: [
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text(
            "Logout",
            style: TextStyle(color: Colors.red),
          ),
          onTap: () => _logout(context),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Future<void> _logout(BuildContext context) async {
    final authService = AuthService();
    await authService.signOut();
    
    if (context.mounted) {
      // Navigate to appropriate login screen based on role
      switch (userRole) {
        case UserRole.admin:
          context.router.replaceAll([const AdminLoginRoute()]);
          break;
        case UserRole.teacher:
          context.router.replaceAll([const TeacherLoginRoute()]);
          break;
        case UserRole.student:
          context.router.replaceAll([const StudentLoginRoute()]);
          break;
      }
    }
  }
}


