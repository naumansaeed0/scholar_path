// lib/flows/teacher/quizzes/teacher_quiz_detail_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class TeacherQuizDetailScreen extends StatefulWidget {
  final String quizId;

  const TeacherQuizDetailScreen({
    super.key,
    @PathParam('quizId') required this.quizId,
  });

  @override
  State<TeacherQuizDetailScreen> createState() => _TeacherQuizDetailScreenState();
}

class _TeacherQuizDetailScreenState extends State<TeacherQuizDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  QuizModel? _quiz;
  ClassModel? _classModel;
  List<Student> _enrolledStudents = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadQuizData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadQuizData() async {
    if (!mounted) return;
    setState(() { _loading = true; _error = null; });

    try {
      final quizService = context.read<QuizService>();
      final classService = context.read<ClassService>();
      final studentService = context.read<StudentService>();

      // 1. Get Quiz (Sync, Cache-first)
      final quiz = quizService.getQuiz(widget.quizId);
      if (quiz == null) throw Exception("Quiz not found");

      ClassModel? classModel;
      List<Student> students = [];

      // 2. Get Class (Sync, Cache-first)
      if ((quiz.classId ?? '').isNotEmpty) {
        classModel = classService.getClass(quiz.classId!);

        // 3. Load Enrolled Students (Parallel)
        if (classModel != null) {
          final studentFutures = classModel.studentIds
              .map((id) => studentService.getStudentByIdFuture(id)) // Use helper
              .toList();
          students = (await Future.wait(studentFutures)).whereType<Student>().toList();
        }
      }

      if (mounted) {
        setState(() {
          _quiz = quiz;
          _classModel = classModel;
          _enrolledStudents = students;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading quiz data: $e");
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_quiz?.title ?? "Quiz Details"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Details", icon: Icon(Icons.info_outline)),
            Tab(text: "Students", icon: Icon(Icons.people_outline)),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: "More Options",
            onSelected: (value) {
              switch (value) {
                case 'edit':
                  context.router.push(AddQuizRoute(quizId: widget.quizId));
                  break;
                case 'delete':
                  _showDeleteConfirmation(theme);
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    const Text('Edit Quiz'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, color: theme.colorScheme.error),
                    const SizedBox(width: 8),
                    const Text('Delete Quiz'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      drawer: const CommonDrawer(),
      body: _loading
          ? const LoadingIndicator()
          : _error != null
          ? Center(child: Text(_error!))
          : _quiz == null
          ? const Center(child: Text("Quiz not found"))
          : Column(
        children: [
          _buildQuizInfoCard(theme),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildDetailsTab(theme),
                _buildStudentsTab(theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizInfoCard(ThemeData theme) {
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.all(AppConstants.screenPadding / 2),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.mediumSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.quiz_outlined, color: colorScheme.primary),
                const SizedBox(width: AppConstants.smallSpacing),
                Expanded(
                  child: Text(
                    _quiz!.title,
                    style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            Text(
              _quiz!.description,
              style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            _buildInfoRow(Icons.question_answer_outlined, "${_quiz!.questions.length} questions", theme),
            _buildInfoRow(Icons.timer_outlined, "${_quiz!.timeLimitMinutes} minutes", theme),
            if (_classModel != null)
              _buildInfoRow(Icons.class_outlined, "Class: ${_classModel!.name}", theme),
            _buildInfoRow(Icons.people_outline, "${_enrolledStudents.length} students enrolled", theme),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.smallSpacing / 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppConstants.itemSpacing),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 1, overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsTab(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Questions",
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppConstants.mediumSpacing),

          if (_quiz!.questions.isEmpty)
            const EmptyStateWidget(message: "No questions added yet.", icon: Icons.quiz_outlined)
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _quiz!.questions.length,
              itemBuilder: (context, index) {
                final question = _quiz!.questions[index];
                return _buildQuestionDisplayCard(index, question, theme);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildQuestionDisplayCard(int index, QuizQuestion question, ThemeData theme) {
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: AppConstants.itemSpacing),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radius),
        side: BorderSide(color: colorScheme.outline.withOpacity(0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.mediumSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  "Question ${index + 1}",
                  style: textTheme.labelMedium?.copyWith(color: colorScheme.primary, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: AppConstants.smallSpacing),
                Expanded(
                  child: Text(
                    question.questionText,
                    style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            ...question.options.asMap().entries.map((optionEntry) {
              final optionIndex = optionEntry.key;
              final option = optionEntry.value;
              final isCorrect = optionIndex == question.correctAnswerIndex;

              return Container(
                margin: const EdgeInsets.only(bottom: AppConstants.smallSpacing / 2),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                decoration: BoxDecoration(
                  color: isCorrect
                      ? AppColors.success.withOpacity(0.1)
                      : colorScheme.surfaceVariant.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                  border: Border.all(
                    color: isCorrect ? AppColors.success : Colors.transparent,
                    width: isCorrect ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      "${String.fromCharCode(65 + optionIndex)}. ",
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isCorrect ? AppColors.success : colorScheme.onSurface,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        option,
                        style: textTheme.bodyMedium?.copyWith(
                          color: isCorrect ? AppColors.success : colorScheme.onSurface,
                        ),
                      ),
                    ),
                    if (isCorrect)
                      Icon(Icons.check_circle, color: AppColors.success, size: 20),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentsTab(ThemeData theme) {
    if (_enrolledStudents.isEmpty) {
      return const EmptyStateWidget(
        message: "No students enrolled in this class.",
        icon: Icons.people_outline,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
      itemCount: _enrolledStudents.length,
      itemBuilder: (context, index) {
        final student = _enrolledStudents[index];
        // TODO: Get actual attempt status
        final attemptStatus = "Not attempted yet";

        return Card(
          margin: const EdgeInsets.symmetric(
            vertical: AppConstants.smallSpacing / 2,
            horizontal: AppConstants.screenPadding / 2,
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(Icons.person_outline, color: theme.colorScheme.primary),
            ),
            title: Text(student.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(student.email, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text(
                  attemptStatus,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                )
              ],
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // Navigate to student performance screen for this quiz
              context.router.push(StudentPerformanceRoute(
                studentId: student.id,
                quizId: _quiz!.id,
                classId: _classModel!.id,
              ));
            },
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(ThemeData theme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Quiz"),
        content: Text("Are you sure you want to delete '${_quiz!.title}'? This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteQuiz();
            },
            style: ElevatedButton.styleFrom(backgroundColor: theme.colorScheme.error),
            child: Text("Delete", style: TextStyle(color: theme.colorScheme.onError)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteQuiz() async {
    try {
      final quizService = context.read<QuizService>();
      final classService = context.read<ClassService>();

      await quizService.deleteQuiz(_quiz!.id);

      if (((_quiz!.classId) ?? '').isNotEmpty && _classModel != null) {
        final updatedClass = _classModel!.copyWith(
          quizIds: _classModel!.quizIds.where((id) => id != _quiz!.id).toList(),
        );
        await classService.updateClass(updatedClass);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Quiz deleted successfully"),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.router.pop(); // Go back to the quiz list
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error deleting quiz: ${e.toString()}"),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}