// lib/flows/student/quizzes/student_quiz_list_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart'; // Use indicator
import 'package:scholar_path/flows/student/widgets/quiz_card.dart'; // Use refactored card
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/widgets/common_drawer.dart'; // Correct path

@RoutePage()
class StudentQuizListScreen extends StatelessWidget {
  const StudentQuizListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get services using Provider
    final authService = context.watch<AuthService>(); // Watch to rebuild if user changes
    final quizService = context.read<QuizService>(); // Read for fetching data
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    // Get current user ID safely
    final studentId = authService.firebaseUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Quizzes"),
        // Theme handles styling
      ),
      drawer: const CommonDrawer(), // Drawer handles its state
      body: studentId == null
          ? Center(child: Text("Not logged in.", style: textTheme.bodyLarge)) // Handle not logged in case
          : FutureBuilder<List<QuizModel>>(
        // Fetch quizzes specific to the student
        future: quizService.getQuizzesByStudent(studentId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator(); // Use refactored indicator
          }

          if (snapshot.hasError) {
            return Center(
                child: Text('Error: ${snapshot.error}',
                    style: textTheme.bodyLarge?.copyWith(color: colorScheme.error)));
          }

          final quizzes = snapshot.data ?? [];

          if (quizzes.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.screenPadding),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.quiz_outlined, // Use outline icon
                      size: 64,
                      color: colorScheme.onSurfaceVariant.withOpacity(0.5),
                    ),
                    const SizedBox(height: AppConstants.mediumSpacing),
                    Text(
                      'No Quizzes Available',
                      style: textTheme.titleLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppConstants.smallSpacing),
                    Text(
                      'Quizzes assigned by your teachers will appear here.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant.withOpacity(0.7),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          // Display list using refactored QuizCard
          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              final quiz = quizzes[index];
              return QuizCard( // Use refactored widget
                quiz: quiz,
                onTap: () => context.router.push(
                  QuizQuestionRoute(quizId: quiz.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}