import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/flows/student/widgets/action_card.dart';
import 'package:scholar_path/flows/student/view_models/dashboard_view_model.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:auto_route/auto_route.dart';
import 'package:scholar_path/core/routes/app_router.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dashboardVM = Provider.of<DashboardViewModel>(context);
    final student = dashboardVM.currentStudent;

    if (student == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
          backgroundColor: AppColors.primary,
          centerTitle: true,
        ),
        body: const Center(child: Text('Loading your profile...')),
      );
    }

    const totalQuizzes = 10;
    const completedQuizzes = 7;
    final double completionRate = totalQuizzes > 0 ? completedQuizzes / totalQuizzes : 0.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: AppColors.primary,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Header
            Container(
              padding: const EdgeInsets.all(AppConstants.cardPadding),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: NetworkImage(student.profilePictureUrl ?? 'https://via.placeholder.com/150'),
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  Text("${student.name}", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const SizedBox(height: 4),
                  Text(student.email, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatItem('Quizzes', '$totalQuizzes'),
                      _buildStatItem('Completed', '$completedQuizzes'),
                      _buildStatItem('Hours', '42'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.largeSpacing),

            // Quiz Progress
            Container(
              padding: const EdgeInsets.all(AppConstants.cardPadding),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: const LinearGradient(colors: [AppColors.success, AppColors.primary]),
                        ),
                        child: const Icon(Icons.trending_up, color: Colors.white),
                      ),
                      const SizedBox(width: 16),
                      const Text('Quiz Progress', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                    ],
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  LinearProgressIndicator(
                    value: completionRate,
                    minHeight: 12,
                    backgroundColor: AppColors.divider,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 8),
                  Text('${(completionRate * 100).toStringAsFixed(1)}% Completed', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.largeSpacing),

            // Action Cards
            ActionCard(
              icon: Icons.settings,
              title: 'Settings',
              subtitle: 'Customize your preferences',
              iconContainerGradient: [AppColors.primary, AppColors.secondary],
              onTap: () => context.router.push(const SettingsRoute()),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            ActionCard(
              icon: Icons.notifications,
              title: 'Notifications',
              subtitle: 'Manage your alerts',
              iconContainerGradient: [AppColors.secondary, AppColors.primaryLight],
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}
