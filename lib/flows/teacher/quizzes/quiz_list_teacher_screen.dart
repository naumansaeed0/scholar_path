// lib/flows/teacher/quizzes/quiz_list_teacher_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/flows/teacher/widgets/quiz_card_teacher.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class QuizListTeacherScreen extends StatelessWidget {
  const QuizListTeacherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get services and theme from Provider
    final quizService = context.read<QuizService>();
    final authService = context.read<AuthService>();
    final theme = Theme.of(context);

    final user = authService.firebaseUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Manage Quizzes")),
        body: const Center(child: Text("Please log in to view quizzes")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Quizzes"),
        // Style from theme
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Create Quiz',
            onPressed: () => context.router.push(AddQuizRoute()),
          ),
        ],
      ),
      drawer: const CommonDrawer(),
      body: StreamBuilder<List<QuizModel>>(
        stream: quizService.getQuizzesByTeacherStream(user.uid), // Use refactored stream
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator();
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final quizzes = snapshot.data ?? [];

          if (quizzes.isEmpty) {
            return const EmptyStateWidget(
              message: "No quizzes created yet.\nTap + to add one.",
              icon: Icons.quiz_outlined,
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              // In a stream-based view, refresh is often not needed,
              // but can be kept for manual pull-to-refresh.
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
              itemCount: quizzes.length,
              itemBuilder: (context, index) {
                final quiz = quizzes[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppConstants.screenPadding / 2),
                  child: QuizCardTeacher( // Use refactored widget
                    quiz: quiz,
                    onEdit: () {
                      context.router.push(AddQuizRoute(quizId: quiz.id));
                    },
                    onDelete: () => _deleteQuiz(context, quiz),
                    onView: () {
                      context.router.push(
                        TeacherQuizDetailRoute(quizId: quiz.id),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _deleteQuiz(BuildContext context, QuizModel quiz) async {
    // Get services from context
    final quizService = context.read<QuizService>();
    final classService = context.read<ClassService>();
    final theme = Theme.of(context);

    // Confirmation Dialog
    final bool? confirmed = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radiusLarge)),
        title: const Text('Confirm Deletion'),
        content: Text('Are you sure you want to delete "${quiz.title}"? This will also remove it from any assigned class.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: theme.colorScheme.error),
            child: Text('Delete', style: TextStyle(color: theme.colorScheme.onError)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      // 1. Delete the quiz itself
      await quizService.deleteQuiz(quiz.id);

      // 2. Remove quiz ID from its class (if associated)
      if (quiz.classId != null && quiz.classId!.isNotEmpty) {
        final classModel = classService.getClass(quiz.classId!); // Use cache-first
        if (classModel != null) {
          final updatedClass = classModel.copyWith(
            quizIds: classModel.quizIds.where((id) => id != quiz.id).toList(),
          );
          await classService.updateClass(updatedClass);
        }
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Quiz deleted successfully"),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error deleting quiz: ${e.toString()}"),
            backgroundColor: theme.colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}