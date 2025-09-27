import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/flows/student/view_models/dashboard_view_model.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:auto_route/auto_route.dart';
import 'package:scholar_path/flows/student/widgets/quiz_card.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';

class QuizListScreen extends StatelessWidget {
  const QuizListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dashboardVM = Provider.of<DashboardViewModel>(context);
    final student = dashboardVM.currentStudent;

    if (student == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Quizzes'),
          centerTitle: true,
          backgroundColor: AppColors.primary,
        ),
        body: const Center(child: Text('Loading your profile...')),
      );
    }

    if (student.classIds.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Quizzes'),
          centerTitle: true,
          backgroundColor: AppColors.primary,
        ),
        body: const Center(child: Text('No classes assigned yet.')),
      );
    }

    final quizService = QuizService();
    final quizzesStream = quizService.getQuizzesByClass(student.classIds.first);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quizzes'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
      ),
      body: StreamBuilder<List<Quiz>>(
        stream: quizzesStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final quizzes = snapshot.data ?? [];
          if (quizzes.isEmpty) {
            return Center(
              child: Text(
                "No quizzes available",
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.screenPadding),
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              final quiz = quizzes[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.itemSpacing),
                child: QuizCard(
                  quiz: quiz,
                  onTap: () => context.router.push(
                    QuizQuestionRoute(quiz: quiz),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
