import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/widgets/common_drawer.dart';
import 'package:scholar_path/services/teacher_service.dart';
import 'package:scholar_path/widgets/common/app_action_card.dart';
import 'package:scholar_path/services/auth_service.dart';

@RoutePage()
class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  final AuthService _authService = AuthService();
  final TeacherService _teacherService = TeacherService();
  String? _userName;
  String? _userEmail;

  @override
  void initState() {
    super.initState();
    final user = _authService.currentUser;
    _userEmail = user?.email;
    final uid = user?.uid;
    if (uid != null) {
      _teacherService.getTeacher(uid).then((teacher) {
        if (mounted) {
          setState(() {
            _userName = teacher?.name;
            _userEmail = teacher?.email ?? _userEmail;
          });
        }
      });
    }
  }

  Widget _buildHomeTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.screenPaddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Hello, Teacher!', style: AppFonts.headlineLarge),
          const SizedBox(height: AppConstants.smallSpacing),
          Text(
            'What would you like to do today?',
            style: AppFonts.bodyMedium.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: AppConstants.screenPaddingLarge),

          // Notifications Section
          Text(
            'Recent Activity',
            style: AppFonts.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppConstants.mediumSpacing),
          _buildNotificationCard(
            icon: Icons.person_add,
            title: 'New Student Registration',
            subtitle: 'John Doe registered in Math 101 class',
            time: '2 hours ago',
            color: Colors.green,
          ),
          const SizedBox(height: AppConstants.itemSpacing),
          _buildNotificationCard(
            icon: Icons.quiz,
            title: 'Quiz Completed',
            subtitle: '5 students completed the Algebra quiz',
            time: '4 hours ago',
            color: Colors.blue,
          ),
          const SizedBox(height: AppConstants.screenPaddingLarge),

          // Quick Actions
          Text(
            'Quick Actions',
            style: AppFonts.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppConstants.mediumSpacing),
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppConstants.itemSpacing,
              mainAxisSpacing: AppConstants.itemSpacing,
            ),
            children: [
              AppActionCard(
                title: "Manage Students",
                icon: Icons.group_outlined,
                onTap: () => context.router.push(const StudentListTeacherRoute()),
              ),
              AppActionCard(
                title: "My Classes",
                icon: Icons.class_outlined,
                onTap: () => context.router.push(const TeacherClassListRoute()),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required Color color,
  }) {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppConstants.smallSpacing),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: AppConstants.mediumSpacing),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppFonts.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppConstants.smallSpacing),
                  Text(
                    subtitle,
                    style: AppFonts.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              time,
              style: AppFonts.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false, // disable back from dashboard
      child: Scaffold(
        appBar: AppBar(
          // FIX: Removing automaticallyImplyLeading: false allows the hamburger icon to show by default
          // If you need to manually enforce it, use: automaticallyImplyLeading: true,
          // Since we want the drawer icon, we simply rely on the presence of `drawer:` below.
          title: const Text("Teacher Dashboard", style: AppFonts.titleLarge),
          centerTitle: true,
          backgroundColor: AppColors.primary,
          elevation: AppConstants.appBarElevation,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        drawer: CommonDrawer(
          userRole: UserRole.teacher,
          userName: _userName,
          userEmail: _userEmail,
        ),
        body: SafeArea(child: _buildHomeTab(context)),
      ),
    );
  }
}