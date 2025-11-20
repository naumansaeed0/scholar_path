// lib/flows/student/classes/student_class_detail_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Import for date formatting
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart'; // Use loading indicator
import 'package:scholar_path/flows/student/widgets/material_card.dart'; // Use refactored card
import 'package:scholar_path/flows/student/widgets/quiz_card.dart'; // Use refactored card
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/models/teacher_model.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/services/teacher_service.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class StudentClassDetailScreen extends StatefulWidget {
  final String classId;

  const StudentClassDetailScreen({
    super.key,
    @PathParam('classId') required this.classId,
  });

  @override
  State<StudentClassDetailScreen> createState() => _StudentClassDetailScreenState();
}

class _StudentClassDetailScreenState extends State<StudentClassDetailScreen>
    with SingleTickerProviderStateMixin {

  late TabController _tabController;

  // State variables
  ClassModel? _classModel;
  Teacher? _teacher;
  Semester? _semester;
  List<MaterialModel> _materials = [];
  List<QuizModel> _quizzes = [];
  bool _isLoading = true;
  String? _error;

  // Date formatter
  final DateFormat _dateFormatter = DateFormat('dd MMM yyyy'); // e.g., 24 Oct 2025

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadClassData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// Loads all data for the class screen.
  Future<void> _loadClassData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    // Access services via Provider
    final classService = context.read<ClassService>();
    final teacherService = context.read<TeacherService>();
    final semesterService = context.read<SemesterService>();
    final materialService = context.read<MaterialService>();
    final quizService = context.read<QuizService>();

    try {
      // 1. Get Class details (Cache-first, synchronous)
      final classModel = classService.getClass(widget.classId);

      if (classModel == null) {
        throw Exception("Class not found.");
      }

      // 2. Get Teacher and Semester (Cache-first, synchronous)
      final teacher = classModel.teacherId.isNotEmpty
          ? teacherService.getTeacher(classModel.teacherId)
          : null;
      final semester = classModel.semesterId.isNotEmpty
          ? semesterService.getSemester(classModel.semesterId)
          : null;

      // 3. Fetch Materials and Quizzes in parallel (Network calls)
      //    Use Future.wait for efficiency
      final List<MaterialModel?> fetchedMaterials = await Future.wait(
          classModel.materialIds.map((id) => materialService.getMaterialByIdFuture(id)).toList()
      );
      final List<QuizModel?> fetchedQuizzes = await Future.wait(
          classModel.quizIds.map((id) => quizService.getQuizByIdFuture(id)).toList()
      );

      // Filter out nulls (if items were not found or errors occurred during fetch)
      final materials = fetchedMaterials.whereType<MaterialModel>().toList();
      final quizzes = fetchedQuizzes.whereType<QuizModel>().toList();


      // 4. Update state once all data is loaded
      if (mounted) {
        setState(() {
          _classModel = classModel;
          _teacher = teacher;
          _semester = semester;
          _materials = materials;
          _quizzes = quizzes;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = "Error loading class data: ${e.toString()}";
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_error!),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
      debugPrint("❌ Error loading class data: $e");
    }
  }

  // Add these helper methods to MaterialService and QuizService
  // They wrap the synchronous cache-first method in a Future for use with Future.wait
  // --- In MaterialService ---
  // Future<MaterialModel?> getMaterialByIdFuture(String id) async => getMaterialById(id);
  // --- In QuizService ---
  // Future<QuizModel?> getQuizByIdFuture(String id) async => getQuizById(id);


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_classModel?.name ?? "Class Details"),
        // backgroundColor handled by theme
        // foregroundColor handled by theme
        bottom: TabBar(
          controller: _tabController,
          // Use theme's TabBarTheme
          indicatorColor: theme.tabBarTheme.indicatorColor ?? colorScheme.onPrimary,
          labelColor: theme.tabBarTheme.labelColor ?? colorScheme.onPrimary,
          unselectedLabelColor: theme.tabBarTheme.unselectedLabelColor ?? colorScheme.onPrimary.withOpacity(0.7),
          tabs: const [
            Tab(text: "Materials", icon: Icon(Icons.menu_book_outlined)), // Use outline icons
            Tab(text: "Quizzes", icon: Icon(Icons.quiz_outlined)),
          ],
        ),
      ),
      drawer: const CommonDrawer(), // Drawer handles its own state now
      body: _buildBody(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_isLoading) {
      return const LoadingIndicator();
    }
    if (_error != null) {
      return Center(child: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Text(_error!, style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.error)),
      ));
    }
    if (_classModel == null) {
      return const Center(child: Text("Class data not available."));
    }

    // Main content structure
    return Column(
      children: [
        _buildClassInfoCard(theme), // Pass theme
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildMaterialsTab(theme), // Pass theme
              _buildQuizzesTab(theme), // Pass theme
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildClassInfoCard(ThemeData theme) {
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Card(
      // Use theme margin/padding/shape/elevation
      margin: const EdgeInsets.all(AppConstants.screenPadding / 2),
      // elevation: theme.cardTheme.elevation,
      // shape: theme.cardTheme.shape,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.mediumSpacing), // Use consistent padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.class_outlined, color: colorScheme.primary), // Use outline icon
                const SizedBox(width: AppConstants.itemSpacing),
                Expanded( // Allow title to wrap or ellipsis
                  child: Text(
                    _classModel!.name,
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      // color: colorScheme.onSurface // Handled by theme
                    ),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            // Use helper for info rows
            if (_teacher != null)
              _buildInfoRow(Icons.person_outline, "Teacher: ${_teacher!.name}", theme),
            if (_semester != null)
              _buildInfoRow(Icons.school_outlined, "Semester: ${_semester!.name}", theme),
            _buildInfoRow(Icons.menu_book_outlined, "${_materials.length} Materials", theme),
            _buildInfoRow(Icons.quiz_outlined, "${_quizzes.length} Quizzes", theme),
          ],
        ),
      ),
    );
  }

  /// Helper widget for info rows in the Card.
  Widget _buildInfoRow(IconData icon, String text, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.smallSpacing / 2), // Add padding between rows
      child: Row(
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant), // Use secondary color
          const SizedBox(width: AppConstants.itemSpacing), // Consistent spacing
          Expanded( // Allow text to wrap
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant, // Use secondary color
              ),
              maxLines: 1, overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildMaterialsTab(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    if (_materials.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.screenPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.menu_book_outlined, size: 64, color: colorScheme.onSurfaceVariant.withOpacity(0.5)),
              const SizedBox(height: AppConstants.mediumSpacing),
              Text(
                "No Materials Available",
                style: textTheme.titleLarge?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppConstants.smallSpacing),
              Text(
                "Materials added by your teacher will appear here.",
                style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant.withOpacity(0.7)),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    // Use ListView with refactored MaterialCard
    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
      itemCount: _materials.length,
      itemBuilder: (context, index) {
        final material = _materials[index];
        return MaterialCard( // Use the refactored widget
          title: material.title,
          // type: // Determine type from fileUrl if needed
          subtitle: "Uploaded: ${_dateFormatter.format(material.createdAt)}",
          // icon: // Let MaterialCard determine icon based on type/extension
          onTap: () {
            // Ensure MaterialViewerRoute is correctly defined in your AppRouter
            context.router.push(MaterialViewerRoute(file: material));
          },
        );
      },
    );
  }

  Widget _buildQuizzesTab(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    if (_quizzes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.screenPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.quiz_outlined, size: 64, color: colorScheme.onSurfaceVariant.withOpacity(0.5)),
              const SizedBox(height: AppConstants.mediumSpacing),
              Text(
                "No Quizzes Available",
                style: textTheme.titleLarge?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppConstants.smallSpacing),
              Text(
                "Quizzes assigned to this class will appear here.",
                style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant.withOpacity(0.7)),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    // Use ListView with refactored QuizCard
    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
      itemCount: _quizzes.length,
      itemBuilder: (context, index) {
        final quiz = _quizzes[index];
        return QuizCard( // Use the refactored widget
          quiz: quiz,
          onTap: () {
            // Ensure QuizQuestionRoute is correctly defined in your AppRouter
            context.router.push(QuizQuestionRoute(quizId: quiz.id));
          },
        );
      },
    );
  }
}

// TODO: Add helper methods to MaterialService and QuizService
// These wrap the synchronous cache-first method in a Future for use with Future.wait
// Add this to lib/services/material_service.dart:
// Future<MaterialModel?> getMaterialByIdFuture(String id) async => getMaterial(id);

// Add this to lib/services/quiz_service.dart:
// Future<QuizModel?> getQuizByIdFuture(String id) async => getQuiz(id);