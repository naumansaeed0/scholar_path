// lib/flows/teacher/classes/teacher_class_detail_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart';
import 'package:scholar_path/flows/admin/widgets/student_card.dart'; // Re-use Admin's StudentCard
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/flows/student/widgets/material_card.dart';
import 'package:scholar_path/flows/teacher/widgets/quiz_card_teacher.dart'; // Use Teacher's QuizCard
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/generate_quiz_service.dart';
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class TeacherClassDetailScreen extends StatefulWidget {
  final String classId;

  const TeacherClassDetailScreen({
    super.key,
    @PathParam('classId') required this.classId,
  });

  @override
  State<TeacherClassDetailScreen> createState() => _TeacherClassDetailScreenState();
}

class _TeacherClassDetailScreenState extends State<TeacherClassDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // State
  ClassModel? _classModel;
  Semester? _semester;
  List<Student> _students = [];
  List<MaterialModel> _materials = [];
  List<QuizModel> _quizzes = [];
  bool _loading = true;
  String? _error;
  bool _isGeneratingQuiz = false; // Loading state for AI button

  final DateFormat _dateFormatter = DateFormat('dd MMM yyyy');

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadClassData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadClassData() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Get services
      final classService = context.read<ClassService>();
      final semesterService = context.read<SemesterService>();
      final studentService = context.read<StudentService>();
      final materialService = context.read<MaterialService>();
      final quizService = context.read<QuizService>();

      // 1. Get Class (Sync, Cache-first)
      final classModel = classService.getClass(widget.classId);
      if (classModel == null) throw Exception("Class not found.");

      // 2. Get Semester (Sync, Cache-first)
      final semester = classModel.semesterId.isNotEmpty
          ? semesterService.getSemester(classModel.semesterId)
          : null;

      // 3. Fetch lists in parallel
      final studentFutures = classModel.studentIds
          .map((id) => studentService.getStudentByIdFuture(id))
          .toList();

      final results = await Future.wait([
        Future.wait(studentFutures),
        materialService.getMaterialsByClass(classModel.id),
        quizService.getQuizzesByClass(classModel.id),
      ]);

      if (mounted) {
        setState(() {
          _classModel = classModel;
          _semester = semester;
          _students = (results[0] as List<Student?>).whereType<Student>().toList();
          _materials = results[1] as List<MaterialModel>;
          _quizzes = results[2] as List<QuizModel>;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading class data: $e");
      if (mounted) {
        setState(() {
          _loading = false;
          _error = "Failed to load class data: $e";
        });
      }
    }
  }

  Future<void> _handleGenerateQuiz(MaterialModel material) async {
    final authService = context.read<AuthService>();
    final genQuizService = context.read<GenerateQuizService>();
    final classService = context.read<ClassService>();

    final user = authService.firebaseUser;
    if (user == null) return;
    if (_isGeneratingQuiz) return; // Prevent double taps

    if (material.fileUrl == null || material.fileUrl!.isEmpty) {
      _showFeedback("Error: Material link is missing.", isError: true);
      return;
    }

    setState(() => _isGeneratingQuiz = true);
    _showFeedback("Generating quiz... Please wait.", isError: false);

    try {
      final newQuizId = await genQuizService.generateQuiz(
        materialId: material.id,
        uploaderId: user.uid,
      );

      // 2. Update the class model in Firestore
      if (_classModel != null) {
        final updatedClass = _classModel!.copyWith(
          quizIds: [..._classModel!.quizIds, newQuizId],
        );
        await classService.updateClass(updatedClass);
      }

      _showFeedback("✅ AI Quiz generated and linked successfully!", isError: false);
      // 3. Reload data and switch tabs
      await _loadClassData();
      _tabController.animateTo(2); // Switch to Quizzes Tab
    } catch (e) {
      _showFeedback("❌ Generation failed: ${e.toString()}", isError: true);
    } finally {
      if (mounted) setState(() => _isGeneratingQuiz = false);
    }
  }

  void _showFeedback(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_classModel?.name ?? "Class Details"),
        // Style from theme
        bottom: TabBar(
          controller: _tabController,
          // Style from theme
          tabs: const [
            Tab(text: "Students", icon: Icon(Icons.people_outline)),
            Tab(text: "Materials", icon: Icon(Icons.menu_book_outlined)),
            Tab(text: "Quizzes", icon: Icon(Icons.quiz_outlined)),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.add),
            tooltip: "Add Content",
            onSelected: (value) {
              switch (value) {
                case 'add_material':
                // TODO: Add route
                // context.router.push(AddMaterialRoute(classId: widget.classId));
                  break;
                case 'add_quiz':
                // TODO: Add route
                // context.router.push(AddQuizRoute(classId: widget.classId));
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'add_material',
                child: Row(
                  children: [
                    Icon(Icons.add_box_outlined, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    const Text('Add Material'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'add_quiz',
                child: Row(
                  children: [
                    Icon(Icons.quiz_outlined, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    const Text('Create Quiz'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      drawer: const CommonDrawer(), // Refactored drawer
      body: _loading
          ? const LoadingIndicator()
          : _error != null
          ? Center(child: Text(_error!))
          : _classModel == null
          ? const Center(child: Text("Class not found"))
          : Column(
        children: [
          _buildClassInfoCard(theme),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildStudentsTab(theme),
                _buildMaterialsTab(theme),
                _buildQuizzesTab(theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassInfoCard(ThemeData theme) {
    return Card(
      margin: const EdgeInsets.all(AppConstants.screenPadding / 2),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.mediumSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _classModel!.name,
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            if (_semester != null)
              _buildInfoRow(Icons.school_outlined, "Semester: ${_semester!.name}", theme),
            _buildInfoRow(Icons.people_outline, "${_students.length} students enrolled", theme),
            _buildInfoRow(Icons.menu_book_outlined, "${_materials.length} materials", theme),
            _buildInfoRow(Icons.quiz_outlined, "${_quizzes.length} quizzes", theme),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text, ThemeData theme) { /* (Same as in StudentClassListScreen) */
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


  Widget _buildStudentsTab(ThemeData theme) {
    if (_students.isEmpty) {
      return const EmptyStateWidget(
        message: "No students enrolled in this class.",
        icon: Icons.people_outline,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
      itemCount: _students.length,
      itemBuilder: (context, index) {
        final student = _students[index];
        // Use the refactored admin widget
        return StudentCard(
          student: student,
          onTap: () {
            // TODO: Navigate to student performance screen
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Viewing performance for ${student.name}")),
            );
          },
          // No delete button here
        );
      },
    );
  }

  Widget _buildMaterialsTab(ThemeData theme) {
    if (_materials.isEmpty) {
      return const EmptyStateWidget(
        message: "No materials uploaded for this class.",
        icon: Icons.menu_book_outlined,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
      itemCount: _materials.length,
      itemBuilder: (context, index) {
        final material = _materials[index];
        // Use the refactored student widget
        return MaterialCard(
          title: material.title,
          subtitle: "Uploaded: ${_dateFormatter.format(material.createdAt)}",
          type: material.fileUrl?.split('.').last.toUpperCase(),
          onTap: () => context.router.push(MaterialViewerRoute(file: material)),
          // Custom trailing widget for AI generation
          trailing: _isGeneratingQuiz
              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
              : TextButton.icon(
            icon: const Icon(Icons.auto_awesome_outlined, size: 18),
            label: const Text("AI Quiz"),
            onPressed: () => _handleGenerateQuiz(material),
          ),
        );
      },
    );
  }

  Widget _buildQuizzesTab(ThemeData theme) {
    if (_quizzes.isEmpty) {
      return const EmptyStateWidget(
        message: "No quizzes created for this class.",
        icon: Icons.quiz_outlined,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
      itemCount: _quizzes.length,
      itemBuilder: (context, index) {
        final quiz = _quizzes[index];
        // Use the refactored teacher widget
        return QuizCardTeacher(
          quiz: quiz,
          onView: () {
            // TODO: Navigate to quiz results/analytics
            // context.router.push(TeacherQuizDetailRoute(quizId: quiz.id));
          },
          onEdit: () {
            // TODO: Navigate to edit quiz
          },
          onDelete: () async {
            // TODO: Add confirmation dialog
            await context.read<QuizService>().deleteQuiz(quiz.id);
            _loadClassData(); // Refresh list
          },
        );
      },
    );
  }
}

// TODO:
// 1. Add `getStudentByIdFuture(String id)` to `StudentService` (File 107).
// 2. Add `AddMaterialRoute` and `AddQuizRoute` to your `app_router.dart`.
// 3. Create the `AddMaterialScreen` and `AddQuizScreen` for teachers.