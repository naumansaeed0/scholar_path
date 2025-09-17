import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/flows/teacher/widgets/quiz_card_teacher.dart';

@RoutePage()
class QuizListTeacherScreen extends StatelessWidget {
  const QuizListTeacherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quizService = QuizService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Quizzes"),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              context.router.push(AddQuizRoute());
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Quiz>>(
        stream: quizService.getAllQuizzes(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Something went wrong."));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final quizzes = snapshot.data!;
          if (quizzes.isEmpty) {
            return const Center(
              child: Text(
                "No quizzes created yet.\nTap + to add one.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              final quiz = quizzes[index];

              return QuizCardTeacher(
                quiz: quiz,
                onEdit: () {
                  context.router.push(AddQuizRoute(quizId: quiz.id));
                },
                onDelete: () => quizService.deleteQuiz(quiz.id),
              );
            },
          );
        },
      ),
    );
  }
}
