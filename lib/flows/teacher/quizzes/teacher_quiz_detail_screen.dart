import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/services/auth_service.dart';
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
  final QuizService _quizService = QuizService();
  final ClassService _classService = ClassService();
  final StudentService _studentService = StudentService();
  final AuthService _authService = AuthService();

  late TabController _tabController;
  QuizModel? _quiz;
  ClassModel? _classModel;
  List<Student> _enrolledStudents = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadQuizData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadQuizData() async {
    try {
      final quiz = await _quizService.getQuiz(widget.quizId);
      if (quiz != null) {
        setState(() => _quiz = quiz);
        
        // Load class data if quiz is associated with a class
        if ((quiz.classId ?? '').isNotEmpty) {
          final classModel = await _classService.getClass(quiz.classId!);
          setState(() => _classModel = classModel);
          
          // Load enrolled students
          if (classModel != null) {
            final List<Student> students = [];
            for (final studentId in classModel.studentIds) {
          final student = await _studentService.getStudentById(studentId);
              if (student != null) {
                students.add(student);
              }
            }
            setState(() => _enrolledStudents = students);
          }
        }
        
        setState(() => _loading = false);
      }
    } catch (e) {
      debugPrint("Error loading quiz data: $e");
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_quiz?.title ?? "Quiz Details"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: "Details", icon: Icon(Icons.info)),
            Tab(text: "Students", icon: Icon(Icons.people)),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'edit':
                  context.router.push(AddQuizRoute(quizId: widget.quizId));
                  break;
                case 'delete':
                  _showDeleteConfirmation();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text('Edit Quiz'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete Quiz'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      drawer: const CommonDrawer(userRole: UserRole.teacher),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _quiz == null
              ? const Center(child: Text("Quiz not found"))
              : Column(
                  children: [
                    _buildQuizInfoCard(),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildDetailsTab(),
                          _buildStudentsTab(),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildQuizInfoCard() {
    return Card(
      margin: const EdgeInsets.all(AppConstants.screenPadding),
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.quiz, color: AppColors.primary),
                const SizedBox(width: AppConstants.smallSpacing),
                Expanded(
                  child: Text(
                    _quiz!.title,
                    style: AppFonts.titleLarge.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            Text(
              _quiz!.description,
              style: AppFonts.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            Row(
              children: [
                Icon(Icons.quiz, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: AppConstants.smallSpacing),
                Text(
                  "${_quiz!.questions.length} questions",
                  style: AppFonts.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppConstants.mediumSpacing),
                Icon(Icons.timer, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: AppConstants.smallSpacing),
                Text(
                  "${_quiz!.timeLimitMinutes} minutes",
                  style: AppFonts.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            if (_classModel != null) ...[
              const SizedBox(height: AppConstants.smallSpacing),
              Row(
                children: [
                  Icon(Icons.class_, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: AppConstants.smallSpacing),
                  Text(
                    "Class: ${_classModel!.name}",
                    style: AppFonts.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppConstants.smallSpacing),
            Row(
              children: [
                Icon(Icons.people, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: AppConstants.smallSpacing),
                Text(
                  "${_enrolledStudents.length} students enrolled",
                  style: AppFonts.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Questions Section
          Text(
            "Questions",
            style: AppFonts.titleLarge.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppConstants.mediumSpacing),
          
          if (_quiz!.questions.isEmpty)
            Card(
              elevation: AppConstants.cardElevation,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.screenPadding),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.quiz, size: 48, color: AppColors.textSecondary),
                      const SizedBox(height: AppConstants.mediumSpacing),
                      Text(
                        "No questions added yet",
                        style: AppFonts.titleMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppConstants.smallSpacing),
                      Text(
                        "Add questions to make this quiz functional",
                        style: AppFonts.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            ..._quiz!.questions.asMap().entries.map((entry) {
              final index = entry.key;
              final question = entry.value;
              return Card(
                elevation: AppConstants.cardElevation,
                margin: const EdgeInsets.only(bottom: AppConstants.itemSpacing),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.screenPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppConstants.smallSpacing,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                            ),
                            child: Text(
                              "Q${index + 1}",
                              style: AppFonts.bodySmall.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppConstants.smallSpacing),
                          Expanded(
                            child: Text(
                              question.questionText,
                              style: AppFonts.bodyLarge.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.mediumSpacing),
                      Text(
                        "Options:",
                        style: AppFonts.bodyMedium.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppConstants.smallSpacing),
                      ...question.options.asMap().entries.map((optionEntry) {
                        final optionIndex = optionEntry.key;
                        final option = optionEntry.value;
                        final isCorrect = optionIndex == question.correctAnswerIndex;
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: AppConstants.smallSpacing),
                          padding: const EdgeInsets.all(AppConstants.smallSpacing),
                          decoration: BoxDecoration(
                            color: isCorrect 
                                ? Colors.green.withOpacity(0.1)
                                : Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                            border: Border.all(
                              color: isCorrect ? Colors.green : Colors.grey,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                "${String.fromCharCode(65 + optionIndex)}. ",
                                style: AppFonts.bodyMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isCorrect ? Colors.green : AppColors.textPrimary,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  option,
                                  style: AppFonts.bodyMedium.copyWith(
                                    color: isCorrect ? Colors.green : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              if (isCorrect)
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 20,
                                ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              );
            }).toList(),
        ],
      ),
    );
  }

  Widget _buildStudentsTab() {
    if (_enrolledStudents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: AppConstants.mediumSpacing),
            Text(
              "No students enrolled",
              style: AppFonts.titleLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppConstants.smallSpacing),
            Text(
              "Students will appear here once enrolled in the class",
              style: AppFonts.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.screenPadding),
      itemCount: _enrolledStudents.length,
      itemBuilder: (context, index) {
        final student = _enrolledStudents[index];
        return Card(
          elevation: AppConstants.cardElevation,
          margin: const EdgeInsets.only(bottom: AppConstants.itemSpacing),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(AppConstants.itemSpacing),
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withOpacity(0.2),
              child: Icon(Icons.person, color: AppColors.primary),
            ),
            title: Text(
              student.name,
              style: AppFonts.bodyLarge.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.email,
                  style: AppFonts.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppConstants.smallSpacing),
                Row(
                  children: [
                    Icon(Icons.quiz, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: AppConstants.smallSpacing),
                    Text(
                      "Not attempted yet", // TODO: Show actual attempt status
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
              // TODO: Navigate to student performance screen
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Student performance for ${student.name}"),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation() {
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
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteQuiz();
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteQuiz() async {
    try {
      await _quizService.deleteQuiz(_quiz!.id);
      
      // Remove quiz from class if it was associated
      if (((_quiz!.classId) ?? '').isNotEmpty && _classModel != null) {
        final updatedClass = _classModel!.copyWith(
          quizIds: _classModel!.quizIds.where((id) => id != _quiz!.id).toList(),
        );
        await _classService.updateClass(updatedClass);
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Quiz deleted successfully"),
            backgroundColor: Colors.green,
          ),
        );
        context.router.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error deleting quiz: ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  

  Future<void> _logout() async {
    await _authService.signOut();
    if (mounted) {
      context.router.replaceAll([const TeacherLoginRoute()]);
    }
  }
}



