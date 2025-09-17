import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/repositories/quiz_repository.dart';
import 'package:scholar_path/widgets/quiz_card.dart';
import 'package:scholar_path/core/routes/app_router.dart';

class QuizListScreen extends StatelessWidget {
  const QuizListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quizRepo = QuizRepository();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Quizzes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<List<Quiz>>(
        stream: quizRepo.getAllQuizzes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          final quizzes = snapshot.data ?? [];
          if (quizzes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.school_outlined, size: 80),
                  SizedBox(height: 16),
                  Text("No quizzes available"),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              final quiz = quizzes[index];
              return QuizCard(
                quiz: quiz,
                onTap: () {
                  // ✅ Navigate to QuizQuestionScreen with the selected quiz
                  context.router.push(
                    QuizQuestionRoute(quiz: quiz),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
