import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/flows/student/widgets/dashboard_card.dart';
import 'package:scholar_path/flows/student/view_models/dashboard_view_model.dart';
import 'package:scholar_path/widgets/common/custom_button.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';

class HomeScreen extends StatelessWidget {
  final Function(int index)? onNavigateToTab;
  const HomeScreen({super.key, this.onNavigateToTab});

  @override
  Widget build(BuildContext context) {
    final dashboardVM = context.watch<DashboardViewModel>();
    final student = dashboardVM.currentStudent;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Home'),
        centerTitle: true,
        elevation: AppConstants.appBarElevation,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting
            Row(
              children: [
                CircleAvatar(
                  radius: AppConstants.avatarSize / 2,
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: Icon(
                    Icons.person,
                    color: AppColors.primary,
                    size: AppConstants.iconSize + 8,
                  ),
                ),
                const SizedBox(width: AppConstants.mediumSpacing),
                Expanded(
                  child: Text(
                    'Hello, ${student?.name ?? "Learner"} 👋',
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.largeSpacing),

            // AI Recommendation
            Container(
              padding: const EdgeInsets.all(AppConstants.cardPadding),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.1),
                    AppColors.background,
                  ],
                ),
                borderRadius: BorderRadius.circular(AppConstants.radius),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb,
                      size: 48, color: AppColors.primary),
                  const SizedBox(width: AppConstants.mediumSpacing),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI Learning Recommendation',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: AppConstants.smallSpacing),
                        const Text(
                          'Based on your recent quizzes, we recommend reviewing Chapter 3: Data Structures.',
                        ),
                        const SizedBox(height: AppConstants.mediumSpacing),
                        CustomButton(
                          text: 'Start Review',
                          onPressed: () => onNavigateToTab?.call(1),
                          fullWidth: false,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.largeSpacing),

            // Quick Access
            Text(
              'Quick Access',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: AppConstants.mediumSpacing,
              mainAxisSpacing: AppConstants.mediumSpacing,
              childAspectRatio: 1,
              children: [
                DashboardCard(
                  title: 'Study Materials',
                  icon: Icons.book,
                  onTap: () => onNavigateToTab?.call(1),
                  color: AppColors.materialsCard,
                ),
                DashboardCard(
                  title: 'Take a Quiz',
                  icon: Icons.quiz,
                  onTap: () => onNavigateToTab?.call(2),
                  color: AppColors.quizCard,
                ),
                DashboardCard(
                  title: 'Track Progress',
                  icon: Icons.bar_chart,
                  onTap: () => onNavigateToTab?.call(3),
                  color: AppColors.progressCard,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
