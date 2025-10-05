import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/services/semester_service.dart';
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
  final AuthService _authService = AuthService();
  final ClassService _classService = ClassService();
  final StudentService _studentService = StudentService();
  final MaterialService _materialService = MaterialService();
  final QuizService _quizService = QuizService();
  final SemesterService _semesterService = SemesterService();

  late TabController _tabController;
  ClassModel? _classModel;
  Semester? _semester;
  List<Student> _students = [];
  List<MaterialModel> _materials = [];
  List<QuizModel> _quizzes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadClassData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadClassData() async {
    try {
      final classModel = await _classService.getClass(widget.classId);
      if (classModel != null) {
        setState(() => _classModel = classModel);
        
        // Load semester data
        if (classModel.semesterId.isNotEmpty) {
          final semester = await _semesterService.getSemester(classModel.semesterId);
          setState(() => _semester = semester);
        }
        
        // Load students
        final List<Student> students = [];
        for (final studentId in classModel.studentIds) {
          final student = await _studentService.getStudentById(studentId);
          if (student != null) {
            students.add(student);
          }
        }
        
        // Load materials for this class via classId filter
        final materials = await _materialService.getMaterialsByClass(classModel.id);
        
        // Load quizzes for this class
        final quizzes = await _quizService.getQuizzesByClass(classModel.id);
        
        setState(() {
          _students = students;
          _materials = materials;
          _quizzes = quizzes;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading class data: $e");
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_classModel?.name ?? "Class Details"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: "Students", icon: Icon(Icons.people)),
            Tab(text: "Materials", icon: Icon(Icons.menu_book)),
            Tab(text: "Quizzes", icon: Icon(Icons.quiz)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Add Material',
            icon: const Icon(Icons.add_box),
            onPressed: () => context.router.push(AddMaterialRoute(classId: widget.classId)),
          ),
        ],
      ),
      drawer: const CommonDrawer(userRole: UserRole.teacher),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _classModel == null
              ? const Center(child: Text("Class not found"))
              : Column(
                  children: [
                    _buildClassInfoCard(),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildStudentsTab(),
                          _buildMaterialsTab(),
                          _buildQuizzesTab(),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildClassInfoCard() {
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
                Icon(Icons.class_, color: AppColors.primary),
                const SizedBox(width: AppConstants.smallSpacing),
                Text(
                  _classModel!.name,
                  style: AppFonts.titleLarge.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            if (_semester != null) ...[
              Row(
                children: [
                  Icon(Icons.school, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: AppConstants.smallSpacing),
                  Text(
                    "Semester: ${_semester!.name}",
                    style: AppFonts.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.smallSpacing),
            ],
            Row(
              children: [
                Icon(Icons.people, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: AppConstants.smallSpacing),
                Text(
                  "${_students.length} students enrolled",
                  style: AppFonts.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.smallSpacing),
            Row(
              children: [
                Icon(Icons.menu_book, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: AppConstants.smallSpacing),
                Text(
                  "${_materials.length} materials uploaded",
                  style: AppFonts.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.smallSpacing),
            Row(
              children: [
                Icon(Icons.quiz, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: AppConstants.smallSpacing),
                Text(
                  "${_quizzes.length} quizzes created",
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

  Widget _buildStudentsTab() {
    if (_students.isEmpty) {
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
              "Students will appear here once enrolled by admin",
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
      itemCount: _students.length,
      itemBuilder: (context, index) {
        final student = _students[index];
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
            subtitle: Text(
              student.email,
              style: AppFonts.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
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

  Widget _buildMaterialsTab() {
    if (_materials.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.menu_book, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: AppConstants.mediumSpacing),
            Text(
              "No materials uploaded",
              style: AppFonts.titleLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppConstants.smallSpacing),
            Text(
              "Upload materials to help your students learn",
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
      itemCount: _materials.length,
      itemBuilder: (context, index) {
        final material = _materials[index];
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
              child: Icon(Icons.menu_book, color: AppColors.primary),
            ),
            title: Text(
              material.title,
              style: AppFonts.bodyLarge.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              material.description,
              style: AppFonts.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: () {
                    // Hook: generate quiz for this material (to be implemented)
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Generate Quiz service not implemented yet')),
                    );
                  },
                  child: const Text('Generate Quiz'),
                ),
                const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textSecondary),
              ],
            ),
            onTap: () {},
          ),
        );
      },
    );
  }

  Widget _buildQuizzesTab() {
    if (_quizzes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.quiz, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: AppConstants.mediumSpacing),
            Text(
              "No quizzes created",
              style: AppFonts.titleLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppConstants.smallSpacing),
            Text(
              "Create quizzes to test your students' knowledge",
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
      itemCount: _quizzes.length,
      itemBuilder: (context, index) {
        final quiz = _quizzes[index];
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
                Text(
                  quiz.description,
                  style: AppFonts.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppConstants.smallSpacing),
                Text(
                  "${quiz.questions.length} questions",
                  style: AppFonts.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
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
                TeacherQuizDetailRoute(quizId: quiz.id),
              );
            },
          ),
        );
      },
    );
  }

  

  Future<void> _logout() async {
    await _authService.signOut();
    if (mounted) {
      context.router.replaceAll([const TeacherLoginRoute()]);
    }
  }
}



