import 'package:auto_route/auto_route.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/flows/teacher/widgets/quiz_card_teacher.dart';

@RoutePage()
class QuizListTeacherScreen extends StatelessWidget {
  const QuizListTeacherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Please log in to view quizzes")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Quizzes", style: AppFonts.titleLarge),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.router.push(AddQuizRoute()),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: QuizService().getQuizzesByTeacherStream(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.quiz,
                    size: 64,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  Text(
                    'No quizzes created yet',
                    style: AppFonts.titleLarge.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppConstants.smallSpacing),
                  Text(
                    'Create your first quiz to test your students',
                    style: AppFonts.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }
          
          final quizzes = snapshot.data!.docs
              .map((doc) => QuizModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
              .toList();

          return RefreshIndicator(
            onRefresh: () async {},
            child: ListView.builder(
              padding: const EdgeInsets.all(AppConstants.screenPadding),
              itemCount: quizzes.length,
              itemBuilder: (context, index) {
                final quiz = quizzes[index];
                return QuizCardTeacher(
                  quiz: quiz,
                  onEdit: () {
                    context.router.push(
                      AddQuizRoute(quizId: quiz.id),
                    );
                  },
                  onDelete: () => _deleteQuiz(context, quiz),
                  onView: () {
                    context.router.push(
                      TeacherQuizDetailRoute(quizId: quiz.id),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _deleteQuiz(BuildContext context, QuizModel quiz) async {
    try {
      await QuizService().deleteQuiz(quiz.id);

      // Remove quiz from class if it was associated
      if (quiz.classId != null && quiz.classId!.isNotEmpty) {
        final classModel = await ClassService().getClass(quiz.classId!);
        if (classModel != null) {
          final updatedClass = classModel.copyWith(
            quizIds: classModel.quizIds.where((id) => id != quiz.id).toList(),
          );
          await ClassService().updateClass(updatedClass);
        }
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Quiz deleted successfully"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error deleting quiz: ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}