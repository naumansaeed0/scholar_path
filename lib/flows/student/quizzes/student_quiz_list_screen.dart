import 'package:auto_route/auto_route.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class StudentQuizListScreen extends StatelessWidget {
  const StudentQuizListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Quizzes"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const CommonDrawer(userRole: UserRole.student),
      body: StreamBuilder<QuerySnapshot>(
          stream: QuizService()
              .getQuizzesByStudentStream(AuthService().currentUser!.uid),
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
                      'No quizzes available',
                      style: AppFonts.titleLarge.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppConstants.smallSpacing),
                    Text(
                      'Your teachers haven\'t created any quizzes yet',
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
                .map((doc) => QuizModel.fromMap(
                    doc.data() as Map<String, dynamic>, doc.id))
                .toList();

            return ListView.builder(
              padding: const EdgeInsets.all(AppConstants.screenPadding),
              itemCount: quizzes.length,
              itemBuilder: (context, index) {
                final quiz = quizzes[index];
                return Card(
                  elevation: AppConstants.cardElevation,
                  margin:
                      const EdgeInsets.only(bottom: AppConstants.itemSpacing),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusLarge),
                  ),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.all(AppConstants.itemSpacing),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withOpacity(0.2),
                      child: Icon(Icons.quiz, color: AppColors.primary),
                    ),
                    title: Text(
                      quiz.title,
                      style: AppFonts.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: AppConstants.smallSpacing),
                        Text(
                          quiz.description,
                          style: AppFonts.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppConstants.smallSpacing),
                        Row(
                          children: [
                            Icon(
                              Icons.quiz,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: AppConstants.smallSpacing),
                            Text(
                              "${quiz.questions.length} questions",
                              style: AppFonts.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: AppConstants.mediumSpacing),
                            Icon(
                              Icons.timer,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: AppConstants.smallSpacing),
                            Text(
                              "${quiz.timeLimitMinutes} min",
                              style: AppFonts.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.smallSpacing),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: AppConstants.smallSpacing),
                            Text(
                              "Created: ${_formatDate(quiz.createdAt)}",
                              style: AppFonts.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    onTap: () {
                      context.router.push(
                        QuizQuestionRoute(quizId: quiz.id),
                      );
                    },
                  ),
                );
              },
            );
          }),
    );
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  

  Future<void> _logout(BuildContext context) async {
    await AuthService().signOut();
    context.router.replaceAll([const StudentLoginRoute()]);
  }
}
