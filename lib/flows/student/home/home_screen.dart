// lib/flows/student/home/home_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/flows/student/widgets/dashboard_card.dart';
import 'package:scholar_path/widgets/common/custom_button.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/flows/student/view_models/dashboard_view_model.dart';

@RoutePage()
class HomeScreen extends StatelessWidget {
  // --- FIX: Removed the onNavigateToTab parameter ---
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dashboardVM = context.watch<DashboardViewModel>();
    final student = dashboardVM.currentStudent;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    // --- FIX: Get the TabsRouter from the context ---
    final tabsRouter = AutoTabsRouter.of(context);

    if (student == null) {
      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Home'),
          centerTitle: true,
        ),
        body: Center(
          child: Text(
            'Loading student data...',
            style: textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ),
      );
    }

    final masteryScore = dashboardVM.overallMasteryScore.toStringAsFixed(0);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Home'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Greeting Section ---
            Row(
              children: [
                CircleAvatar(
                  radius: AppConstants.iconSize * 1.2,
                  backgroundColor: colorScheme.primary.withOpacity(0.1),
                  child: Icon(
                    Icons.person_outline,
                    color: colorScheme.primary,
                    size: AppConstants.iconSize * 1.5,
                  ),
                ),
                const SizedBox(width: AppConstants.mediumSpacing),
                Expanded(
                  child: Text(
                    'Hello, ${student.name} 👋',
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.largeSpacing),

            // --- AI Recommendation Section ---
            Container(
              padding: const EdgeInsets.all(AppConstants.mediumSpacing),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(AppConstants.radius),
                border: Border.all(
                  color: colorScheme.primary.withOpacity(0.2),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    size: 36,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: AppConstants.itemSpacing),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI Learning Tip',
                          style: textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: AppConstants.smallSpacing / 2),
                        Text(
                          'Based on your ${masteryScore}% Mastery Score, focus on scheduling practice quizzes in the Planner to improve.',
                          style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: AppConstants.itemSpacing),
                        // --- FIX: Use tabsRouter ---
                        CustomButton(
                          text: 'Go to Planner',
                          onPressed: () => tabsRouter.setActiveIndex(3), // Navigate to Planner (Index 3)
                          fullWidth: false,
                          isSecondary: true,
                          leadingIcon: Icons.calendar_today_outlined,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.largeSpacing * 1.5),

            // --- Quick Access Section ---
            Text(
              'Quick Access',
              style: textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: AppConstants.mediumSpacing,
              mainAxisSpacing: AppConstants.mediumSpacing,
              childAspectRatio: 1.1,
              children: [
                // --- FIX: Use tabsRouter for all taps ---
                DashboardCard(
                  title: 'Materials',
                  icon: Icons.menu_book_outlined,
                  onTap: () => tabsRouter.setActiveIndex(1), // Index 1
                  color: AppColors.materialsCard,
                ),
                DashboardCard(
                  title: 'Quizzes',
                  icon: Icons.quiz_outlined,
                  onTap: () => tabsRouter.setActiveIndex(2), // Index 2
                  color: AppColors.quizCard,
                ),
                DashboardCard(
                  title: 'Mastery: ${masteryScore}%',
                  icon: Icons.show_chart_outlined,
                  onTap: () => tabsRouter.setActiveIndex(4), // Index 4 (Profile)
                  color: AppColors.progressCard,
                ),
                DashboardCard(
                  title: 'Planner',
                  icon: Icons.calendar_today_outlined,
                  onTap: () => tabsRouter.setActiveIndex(3), // Index 3
                  color: AppColors.secondary,
                ),
              ],
            ),
            const SizedBox(height: AppConstants.largeSpacing),
          ],
        ),
      ),
    );
  }
}