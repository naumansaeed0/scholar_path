// lib/flows/student/quizzes/student_quiz_list_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/flows/student/view_models/dashboard_view_model.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/models/quiz_result.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/generate_quiz_service.dart';
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/widgets/common/custom_button.dart';

@RoutePage()
class StudentQuizListScreen extends StatefulWidget {
  const StudentQuizListScreen({super.key});

  @override
  State<StudentQuizListScreen> createState() => _StudentQuizListScreenState();
}

class _StudentQuizListScreenState extends State<StudentQuizListScreen> {
  // We use the DashboardViewModel because it already fetches everything we need
  bool _isGenerating = false;

  // --- Dialog to pick material (Alternative workflow) ---
  Future<void> _showMaterialPicker() async {
    final user = context.read<AuthService>().firebaseUser;
    if (user == null) return;

    final materialService = context.read<MaterialService>();
    final allMaterials = await materialService.getMaterialsByStudent(user.uid);
    // Only show MY uploaded materials
    final myMaterials = allMaterials.where((m) => m.ownerStudentId == user.uid).toList();

    if (!mounted) return;

    if (myMaterials.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Upload a material first to generate a quiz.")));
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Generate Quiz From..."),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: myMaterials.length,
            itemBuilder: (ctx, index) {
              final material = myMaterials[index];
              return ListTile(
                leading: const Icon(Icons.description, color: Colors.blue),
                title: Text(material.title),
                subtitle: Text(material.fileUrl?.split('.').last.toUpperCase() ?? "FILE"),
                onTap: () {
                  Navigator.pop(ctx);
                  _generateQuiz(material);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
        ],
      ),
    );
  }

  Future<void> _generateQuiz(MaterialModel material) async {
    setState(() => _isGenerating = true);
    try {
      final user = context.read<AuthService>().firebaseUser!;
      final genService = context.read<GenerateQuizService>();
      final dashboardVM = context.read<DashboardViewModel>();

      if (material.fileUrl == null) throw Exception("File URL missing");

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Generating quiz...")));

      await genService.generateQuiz(
          materialId: material.id,
          uploaderId: user.uid
      );

      // Force Refresh the Dashboard VM to pull the new quiz
      await dashboardVM.loadCurrentStudent(user.uid, forceRefresh: true);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Success! Quiz generated.")));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed: $e"), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboardVM = context.watch<DashboardViewModel>();
    final theme = Theme.of(context);

    if (dashboardVM.isLoading && dashboardVM.quizzes.isEmpty) {
      return const LoadingIndicator();
    }

    final quizzes = dashboardVM.quizzes;
    final results = dashboardVM.quizResults;

    // Create a map for fast lookup of results
    final Map<String, QuizResult> attemptMap = {};
    for (var r in results) {
      attemptMap[r.quizId] = r; // Stores last attempt
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Quizzes"),
        automaticallyImplyLeading: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isGenerating ? null : _showMaterialPicker,
        icon: _isGenerating
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : const Icon(Icons.auto_awesome),
        label: Text(_isGenerating ? "Generating..." : "Generate New"),
        backgroundColor: theme.colorScheme.primary,
      ),
      body: quizzes.isEmpty
          ? const EmptyStateWidget(
        message: "No quizzes found.\nGenerate one from your materials!",
        icon: Icons.quiz_outlined,
      )
          : RefreshIndicator(
        onRefresh: () async {
          final user = context.read<AuthService>().firebaseUser;
          if (user != null) await dashboardVM.loadCurrentStudent(user.uid, forceRefresh: true);
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(AppConstants.screenPadding),
          itemCount: quizzes.length,
          itemBuilder: (context, index) {
            final quiz = quizzes[index];
            final attempt = attemptMap[quiz.id];
            final isAttempted = attempt != null;

            return Card(
              margin: const EdgeInsets.only(bottom: AppConstants.mediumSpacing),
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radius)),
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.mediumSpacing),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.quiz, color: theme.colorScheme.primary),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(quiz.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text("${quiz.questions.length} Qs • ${quiz.timeLimitMinutes} mins", style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (isAttempted)
                          Chip(
                            label: Text("Score: ${attempt!.score.toInt()}%", style: const TextStyle(color: Colors.white, fontSize: 12)),
                            backgroundColor: _getScoreColor(attempt.score),
                            padding: EdgeInsets.zero,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          )
                        else
                          Text("Not Attempted", style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),

                        SizedBox(
                          height: 48,
                          child: CustomButton(
                            text: isAttempted ? "Retake" : "Start",
                            onPressed: () {
                              // Navigate and refresh on return
                              context.router.push(QuizQuestionRoute(quizId: quiz.id)).then((_) async {
                                final user = context.read<AuthService>().firebaseUser;
                                if (user != null) await dashboardVM.loadCurrentStudent(user.uid, forceRefresh: true);
                              });
                            },
                            isSecondary: isAttempted,
                            fullWidth: false,
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }
}