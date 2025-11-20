// lib/flows/teacher/notifications/teacher_notifications_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/quiz_result_service.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/widgets/common_drawer.dart';
import 'package:intl/intl.dart';

@RoutePage()
class TeacherNotificationsScreen extends StatefulWidget {
  const TeacherNotificationsScreen({super.key});

  @override
  State<TeacherNotificationsScreen> createState() => _TeacherNotificationsScreenState();
}

class _TeacherNotificationsScreenState extends State<TeacherNotificationsScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _notifications = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadNotifications();
    });
  }

  Future<void> _loadNotifications() async {
    if (!mounted) return;
    setState(() => _loading = true);

    try {
      final user = context.read<AuthService>().firebaseUser;
      if (user == null) throw Exception("Not logged in");

      final quizService = context.read<QuizService>();
      final resultService = context.read<QuizResultService>();
      final studentService = context.read<StudentService>();

      // 1. Get all quizzes created by this teacher
      // (Using the stream method as a future to get the snapshot)
      final quizzes = await quizService.getQuizzesByTeacherStream(user.uid).first;

      final List<Map<String, dynamic>> loadedNotifications = [];

      // 2. Get results for each quiz
      // (In a real production app, we would have a 'notifications' collection.
      // Since we don't, we generate notifications from recent activity.)
      for (var quiz in quizzes) {
        final results = await resultService.getResultsByQuiz(quiz.id);

        for (var result in results) {
          // Fetch student info to display name
          final student = await studentService.getStudentByIdFuture(result.studentId);
          if (student != null) {
            loadedNotifications.add({
              'type': 'quiz_completion',
              'title': 'Quiz Completed',
              'subtitle': '${student.name} scored ${result.score.toInt()}% on ${quiz.title}',
              'time': result.completedAt,
              'icon': Icons.assignment_turned_in,
              'color': result.score >= 80 ? Colors.green : Colors.blue,
              'isRead': false, // We don't track read state in DB yet
              'id': result.id,
            });
          }
        }
      }

      // 3. Sort by time descending (newest first)
      loadedNotifications.sort((a, b) => (b['time'] as DateTime).compareTo(a['time'] as DateTime));

      if (mounted) {
        setState(() {
          _notifications = loadedNotifications;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading notifications: $e");
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
      ),
      drawer: const CommonDrawer(),
      body: _loading
          ? const LoadingIndicator()
          : _notifications.isEmpty
          ? const EmptyStateWidget(
        message: "You're all caught up! No recent activity.",
        icon: Icons.notifications_none_outlined,
      )
          : ListView.builder(
        padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
        itemCount: _notifications.length,
        itemBuilder: (context, index) {
          final notification = _notifications[index];
          return _buildNotificationCard(notification, theme);
        },
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification, ThemeData theme) {
    final color = notification['color'] as Color;
    final time = notification['time'] as DateTime;

    return Card(
      margin: const EdgeInsets.symmetric(
        vertical: AppConstants.smallSpacing / 2,
        horizontal: AppConstants.screenPadding / 2,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppConstants.mediumSpacing),
        leading: Container(
          padding: const EdgeInsets.all(AppConstants.smallSpacing),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppConstants.radius),
          ),
          child: Icon(notification['icon'] as IconData, color: color, size: 24),
        ),
        title: Text(
          notification['title'] as String,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppConstants.smallSpacing / 2),
            Text(
              notification['subtitle'] as String,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppConstants.smallSpacing),
            Text(
              DateFormat.yMMMd().add_jm().format(time), // e.g. Oct 24, 2025 5:30 PM
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _markAllAsRead() {
    // Since we calculate notifications dynamically, "marking as read"
    // doesn't persist without a DB change. For UI effect:
    setState(() {
      // In a real app, this would update a 'lastReadTime' in the teacher's profile
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("All marked as read")));
  }
}