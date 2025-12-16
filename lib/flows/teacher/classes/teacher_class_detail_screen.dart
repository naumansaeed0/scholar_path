// lib/flows/teacher/classes/teacher_class_detail_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart';
import 'package:scholar_path/flows/admin/widgets/student_card.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/flows/student/widgets/material_card.dart';
import 'package:scholar_path/flows/teacher/widgets/quiz_card_teacher.dart';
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

  // Data State
  ClassModel? _classModel;
  Semester? _semester;
  List<Student> _students = [];
  List<MaterialModel> _materials = [];
  List<QuizModel> _quizzes = [];

  // UI State
  bool _loading = true;
  String? _error;
  String? _generatingMaterialId; // Tracks which material is currently generating a quiz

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
      final classService = context.read<ClassService>();
      final semesterService = context.read<SemesterService>();
      final studentService = context.read<StudentService>();
      final materialService = context.read<MaterialService>();
      final quizService = context.read<QuizService>();

      // 1. Get Class
      final classModel = classService.getClass(widget.classId);
      if (classModel == null) throw Exception("Class not found.");

      // 2. Get Semester
      final semester = classModel.semesterId.isNotEmpty
          ? semesterService.getSemester(classModel.semesterId)
          : null;

      // 3. Fetch Students, Materials, Quizzes in parallel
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
      if (mounted) {
        setState(() {
          _loading = false;
          _error = "Failed to load class data: $e";
        });
      }
    }
  }

  // --- THIS IS THE GENERATE QUIZ LOGIC ---
  Future<void> _handleGenerateQuiz(MaterialModel material) async {
    if (_generatingMaterialId != null) return; // Prevent concurrent generation

    // Check for valid file URL
    if (material.fileUrl == null || material.fileUrl!.isEmpty) {
      _showFeedback("Error: Material link is missing.", isError: true);
      return;
    }

    final user = context.read<AuthService>().firebaseUser;
    if (user == null) return;

    setState(() => _generatingMaterialId = material.id);
    _showFeedback("Generating quiz from ${material.title}...", isError: false);

    try {
      final genQuizService = context.read<GenerateQuizService>();
      final classService = context.read<ClassService>();

      // 1. Call AI Service (Creates Quiz in 'quizzes' collection)
      final newQuizId = await genQuizService.generateQuiz(
        materialId: material.id,
        uploaderId: user.uid,
      );

      // 2. Update Class (Link Quiz)
      // We fetch the latest class object to ensure we don't overwrite recent changes
      if (_classModel != null) {
        final currentClass = await classService.getClassByIdFuture(_classModel!.id);

        if (currentClass != null) {
          final updatedClass = currentClass.copyWith(
            quizIds: [...currentClass.quizIds, newQuizId],
          );
          await classService.updateClass(updatedClass);
        }
      }

      _showFeedback("✅ AI Quiz generated successfully!", isError: false);

      // 3. Refresh Data & Switch Tab
      await _loadClassData();
      if (mounted) _tabController.animateTo(2); // Go to Quizzes tab

    } catch (e) {
      _showFeedback("Generation failed: ${e.toString()}", isError: true);
    } finally {
      if (mounted) setState(() => _generatingMaterialId = null);
    }
  }

  void _showFeedback(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_classModel?.name ?? "Class Details"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Students", icon: Icon(Icons.people_outline)),
            Tab(text: "Materials", icon: Icon(Icons.menu_book_outlined)),
            Tab(text: "Quizzes", icon: Icon(Icons.quiz_outlined)),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.add),
            onSelected: (value) {
              if (value == 'add_material') {
                context.router.push(AddMaterialRoute(classId: widget.classId)).then((_) => _loadClassData());
              } else if (value == 'add_quiz') {
                context.router.push(AddQuizRoute(classId: widget.classId)).then((_) => _loadClassData());
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'add_material', child: Row(children: [Icon(Icons.upload_file, color: theme.colorScheme.primary), SizedBox(width: 8), Text('Upload Material')])),
              PopupMenuItem(value: 'add_quiz', child: Row(children: [Icon(Icons.quiz, color: theme.colorScheme.primary), SizedBox(width: 8), Text('Create Quiz')])),
            ],
          ),
        ],
      ),
      drawer: const CommonDrawer(),
      body: _loading
          ? const LoadingIndicator()
          : _error != null
          ? Center(child: Text(_error!))
          : _classModel == null
          ? const Center(child: Text("Class not found"))
          : TabBarView(
        controller: _tabController,
        children: [
          _buildStudentsTab(theme),
          _buildMaterialsTab(theme),
          _buildQuizzesTab(theme),
        ],
      ),
    );
  }

  Widget _buildStudentsTab(ThemeData theme) {
    if (_students.isEmpty) {
      return const EmptyStateWidget(message: "No students enrolled.", icon: Icons.people_outline);
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
      itemCount: _students.length,
      itemBuilder: (context, index) {
        return StudentCard(
          student: _students[index],
          onTap: () => context.router.push(StudentPerformanceRoute(studentId: _students[index].id, classId: _classModel!.id)),
        );
      },
    );
  }

  Widget _buildMaterialsTab(ThemeData theme) {
    if (_materials.isEmpty) {
      return const EmptyStateWidget(message: "No materials uploaded.", icon: Icons.menu_book_outlined);
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
      itemCount: _materials.length,
      itemBuilder: (context, index) {
        final material = _materials[index];
        final isGenerating = _generatingMaterialId == material.id;

        return MaterialCard(
          title: material.title,
          subtitle: "Uploaded: ${_dateFormatter.format(material.createdAt)}",
          type: material.fileUrl?.split('.').last.toUpperCase(),
          onTap: () => context.router.push(MaterialViewerRoute(file: material)),

          // --- AI GENERATE BUTTON ---
          trailing: isGenerating
              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
              : IconButton(
            icon: const Icon(Icons.auto_awesome_outlined),
            color: theme.colorScheme.primary,
            tooltip: "Generate Quiz (AI)",
            onPressed: () => _handleGenerateQuiz(material),
          ),
          // -------------------------
        );
      },
    );
  }

  Widget _buildQuizzesTab(ThemeData theme) {
    if (_quizzes.isEmpty) {
      return const EmptyStateWidget(message: "No quizzes created.", icon: Icons.quiz_outlined);
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
      itemCount: _quizzes.length,
      itemBuilder: (context, index) {
        final quiz = _quizzes[index];
        return QuizCardTeacher(
          quiz: quiz,
          onView: () => context.router.push(TeacherQuizDetailRoute(quizId: quiz.id)),
          onEdit: () => context.router.push(AddQuizRoute(quizId: quiz.id, classId: widget.classId)).then((_) => _loadClassData()),
          onDelete: () async {
            final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: Text("Delete Quiz?"), actions: [TextButton(onPressed: ()=>Navigator.pop(ctx, false), child: Text("Cancel")), TextButton(onPressed: ()=>Navigator.pop(ctx, true), child: Text("Delete"))]));
            if (confirm == true) {
              await context.read<QuizService>().deleteQuiz(quiz.id);
              _loadClassData(); // Refresh list
            }
          },
        );
      },
    );
  }
}