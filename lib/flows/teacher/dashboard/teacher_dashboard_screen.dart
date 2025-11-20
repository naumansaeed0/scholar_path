// lib/flows/teacher/dashboard/teacher_dashboard_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/responsive.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/flows/teacher/view_models/teacher_dashboard_view_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/widgets/common/app_action_card.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthService>().firebaseUser;
      if (user != null) {
        context.read<TeacherDashboardViewModel>().loadDashboardData(user.uid);
      }
    });
  }

  Widget _buildHomeTab(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final teacherName = context.watch<AuthService>().appUser?.name ?? "Teacher";

    // Watch the view model
    final viewModel = context.watch<TeacherDashboardViewModel>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting
          Text(
            'Hello, $teacherName! 👋',
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppConstants.smallSpacing),
          Text(
            'Here is what is happening in your classes.',
            style: textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppConstants.largeSpacing),

          // --- Recent Activity (Real Data) ---
          Text(
            'Recent Activity',
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppConstants.mediumSpacing),

          if (viewModel.isLoading)
            const Center(child: Padding(
              padding: EdgeInsets.all(20.0),
              child: LoadingIndicator(),
            ))
          else if (viewModel.activities.isEmpty)
            _buildEmptyActivity(theme)
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: viewModel.activities.length > 5 ? 5 : viewModel.activities.length, // Show max 5
              itemBuilder: (context, index) {
                final activity = viewModel.activities[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppConstants.itemSpacing),
                  child: _buildNotificationCard(
                    context: context,
                    icon: activity.icon,
                    title: activity.title,
                    subtitle: activity.subtitle,
                    time: _timeAgo(activity.timestamp),
                    color: activity.color,
                  ),
                );
              },
            ),

          const SizedBox(height: AppConstants.largeSpacing),

          // --- Quick Actions (Resized) ---
          Text(
            'Quick Actions',
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppConstants.mediumSpacing),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = Responsive.columnsForWidth(
                constraints.maxWidth,
                min: 1, // 1 column on mobile looks better for rectangular cards
                max: 2,
              );
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: columns,
                crossAxisSpacing: AppConstants.itemSpacing,
                mainAxisSpacing: AppConstants.itemSpacing,
                childAspectRatio: 2.5, // <--- THIS FIXES THE HUGE BUTTONS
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
                  AppActionCard(
                    title: "Create Quiz",
                    icon: Icons.add_task_outlined,
                    onTap: () => context.router.push(AddQuizRoute()),
                  ),
                  AppActionCard(
                    title: "Upload Material",
                    icon: Icons.upload_file_outlined,
                    onTap: () => context.router.push(AddMaterialRoute()),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyActivity(ThemeData theme) {
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.mediumSpacing),
        child: Row(
          children: [
            Icon(Icons.notifications_off_outlined, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 12),
            Text("No recent activity.", style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required Color color,
  }) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radius)),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.mediumSpacing),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withAlpha(26), // Fixed opacity
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: AppConstants.mediumSpacing),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    time,
                    style: textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant.withOpacity(0.7)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 0) return "${diff.inDays}d ago";
    if (diff.inHours > 0) return "${diff.inHours}h ago";
    if (diff.inMinutes > 0) return "${diff.inMinutes}m ago";
    return "Just now";
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {},
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Teacher Dashboard"),
          centerTitle: true,
        ),
        drawer: const CommonDrawer(),
        body: SafeArea(child: _buildHomeTab(context)),
      ),
    );
  }
}