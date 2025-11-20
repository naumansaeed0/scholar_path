// lib/widgets/common_drawer.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/services/auth_service.dart';

class CommonDrawer extends StatelessWidget {
  const CommonDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final userRole = authService.userRole;
    final appUser = authService.appUser;
    final firebaseUser = authService.firebaseUser;

    String? userName;
    String? userEmail;

    // 1. Try to get data from the Database Object (Student/Teacher/Admin models)
    if (appUser != null) {
      try {
        // Access properties dynamically since models share these fields
        userName = (appUser as dynamic).name;
        userEmail = (appUser as dynamic).email;
      } catch (e) {
        // Ignore casting errors
      }
    }

    // 2. Fallback to Firebase Auth data if DB data is missing
    if ((userName == null || userName.isEmpty) && firebaseUser != null) {
      userName = firebaseUser.displayName;
    }
    if ((userEmail == null || userEmail.isEmpty) && firebaseUser != null) {
      userEmail = firebaseUser.email;
    }

    // 3. Force Defaults based on Role (The Fix for Admin)
    if (userRole == UserRole.admin) {
      if (userName == null || userName.isEmpty) userName = "Administrator";
      if (userEmail == null || userEmail.isEmpty) userEmail = "admin@scholarpath.com";
    } else if (userRole == UserRole.teacher) {
      if (userName == null || userName.isEmpty) userName = "Teacher";
    } else if (userRole == UserRole.student) {
      if (userName == null || userName.isEmpty) userName = "Student";
    }

    // 4. Final Fallback
    userName ??= "User";
    userEmail ??= "";

    return Drawer(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero, // Fixes the "cut" header issue
              children: [
                _buildDrawerHeader(context, userRole, userName, userEmail),
                ..._buildMenuItems(context, userRole),
              ],
            ),
          ),
          _buildLogoutButton(context),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader(BuildContext context, UserRole userRole, String userName, String userEmail) {
    final theme = Theme.of(context);
    String roleLabel = "";
    IconData icon = Icons.person;

    switch (userRole) {
      case UserRole.admin:
        roleLabel = "Admin Panel";
        icon = Icons.admin_panel_settings_outlined;
        break;
      case UserRole.teacher:
        roleLabel = "Teacher Panel";
        icon = Icons.school_outlined;
        break;
      case UserRole.student:
        roleLabel = "Student Panel";
        icon = Icons.person_outline;
        break;
      case UserRole.none:
        roleLabel = "Guest";
        break;
    }

    return UserAccountsDrawerHeader(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        image: DecorationImage(
          image: const AssetImage('assets/logo.png'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
              theme.colorScheme.primary.withOpacity(0.85),
              BlendMode.darken
          ),
        ),
      ),
      accountName: Text(
        userName,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
      ),
      accountEmail: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (userEmail.isNotEmpty) Text(userEmail, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4)
            ),
            child: Text(roleLabel, style: const TextStyle(fontSize: 10, color: Colors.white)),
          )
        ],
      ),
      currentAccountPicture: CircleAvatar(
        backgroundColor: Colors.white,
        child: Icon(icon, size: 36, color: theme.colorScheme.primary),
      ),
    );
  }

  List<Widget> _buildMenuItems(BuildContext context, UserRole userRole) {
    if (userRole == UserRole.admin) {
      return [
        _buildTile(context, Icons.dashboard_outlined, "Dashboard", const AdminDashboardRoute()),
        _buildTile(context, Icons.people_outline, "Students", const StudentListRoute()),
        _buildTile(context, Icons.school_outlined, "Teachers", const TeacherListRoute()),
        _buildTile(context, Icons.class_outlined, "Classes", const ClassListRoute()),
        _buildTile(context, Icons.calendar_today_outlined, "Semesters", const SemesterListRoute()),
        const Divider(),
        _buildTile(context, Icons.settings_outlined, "Settings", const AdminSettingsRoute()),
      ];
    } else if (userRole == UserRole.teacher) {
      return [
        _buildTile(context, Icons.dashboard_outlined, "Dashboard", const TeacherDashboardRoute()),
        _buildTile(context, Icons.class_outlined, "My Classes", const TeacherClassListRoute()),
        _buildTile(context, Icons.menu_book_outlined, "Materials", const MaterialListRoute()),
        _buildTile(context, Icons.quiz_outlined, "Quizzes", const QuizListTeacherRoute()),
        _buildTile(context, Icons.group_outlined, "Students", const StudentListTeacherRoute()),
        _buildTile(context, Icons.analytics_outlined, "Performance", StudentPerformanceRoute()),
        const Divider(),
        _buildTile(context, Icons.notifications_outlined, "Notifications", const TeacherNotificationsRoute()),
        _buildTile(context, Icons.settings_outlined, "Settings", const TeacherSettingsRoute()),
      ];
    } else if (userRole == UserRole.student) {
      return [
        _buildTile(context, Icons.dashboard_outlined, "Dashboard", DashboardRoute()),
        _buildTile(context, Icons.class_outlined, "My Classes", const StudentClassListRoute()),
      ];
    }
    return [];
  }

  Widget _buildTile(BuildContext context, IconData icon, String title, PageRouteInfo route) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(title, style: theme.textTheme.titleMedium),
      dense: true,
      onTap: () {
        Navigator.pop(context);
        context.router.replaceAll([route]);
      },
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        const Divider(),
        ListTile(
          leading: Icon(Icons.logout, color: theme.colorScheme.error),
          title: Text(
            "Logout",
            style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.error),
          ),
          onTap: () => _logout(context),
          dense: true,
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Future<void> _logout(BuildContext context) async {
    Navigator.pop(context);
    final authService = context.read<AuthService>();
    await authService.signOut();
    if (context.mounted) {
      context.router.replaceAll([const RoleSelectionRoute()]);
    }
  }
}