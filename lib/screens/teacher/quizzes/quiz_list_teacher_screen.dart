import 'package:auto_route/auto_route.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/widgets/teacher/quiz_card_teacher.dart';

@RoutePage()
class QuizListTeacherScreen extends StatelessWidget {
  const QuizListTeacherScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('quizzes').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Something went wrong."));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final quizzes = snapshot.data!.docs;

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
              final quizData = quizzes[index].data() as Map<String, dynamic>;

              return QuizCardTeacher(
                quizData: quizData,
                onEdit: () {
                  context.router.push(
                    AddQuizRoute(quizId: quizzes[index].id),
                  );
                },
                onDelete: () {
                  FirebaseFirestore.instance
                      .collection('quizzes')
                      .doc(quizzes[index].id)
                      .delete();
                },
              );
            },
          );
        },
      ),
    );
  }
}
