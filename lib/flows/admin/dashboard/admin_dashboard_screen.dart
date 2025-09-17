import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/admin_action_card.dart';


@RoutePage()
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        elevation: AppConstants.appBarElevation,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              // TODO: Implement proper logout
              context.router.replace(const AdminLoginRoute());
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPaddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: AppFonts.headlineLarge.copyWith(color: AppColors.primary),
            ),
            const SizedBox(height: AppConstants.itemSpacing),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: AppConstants.screenPadding,
                mainAxisSpacing: AppConstants.screenPadding,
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
                  // AdminActionCard(
                  //   title: 'System Settings',
                  //   icon: Icons.settings_rounded,
                  //   onTap: () => context.router.push(const SystemSettingsRoute()),
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
