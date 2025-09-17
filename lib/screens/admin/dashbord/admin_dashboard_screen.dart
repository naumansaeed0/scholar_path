import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/widgets/admin/admin_action_card.dart';

@RoutePage()
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        elevation: 4.0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              // TODO: Implement logout logic
              context.router.replace(const AdminLoginRoute());
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                children: [
                  AdminActionCard(
                    title: 'Manage Classes',
                    icon: Icons.school_rounded,
                    onTap: () => context.router.push(const ClassListRoute()),
                  ),
                  AdminActionCard(
                    title: 'Manage Teachers',
                    icon: Icons.person_rounded,
                    onTap: () => context.router.push(const TeacherListRoute()),
                  ),
                  AdminActionCard(
                    title: 'Manage Semesters',
                    icon: Icons.calendar_month_rounded,
                    onTap: () => context.router.push(const SemesterListRoute()),
                  ),
                  AdminActionCard(
                    title: 'View Students',
                    icon: Icons.group_rounded,
                    onTap: () => context.router.push(const StudentListRoute()),
                  ),
                  // Additional cards for future features
                  AdminActionCard(
                    title: 'Approve Users',
                    icon: Icons.verified_user_rounded,
                    onTap: () => context.router.push(const ApproveUsersRoute()),
                  ),
                  AdminActionCard(
                    title: 'System Settings',
                    icon: Icons.settings_rounded,
                    onTap: () => context.router.push(const SystemSettingsRoute()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}