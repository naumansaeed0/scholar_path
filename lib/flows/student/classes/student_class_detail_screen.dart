import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/teacher_model.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/teacher_service.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/services/quiz_service.dart';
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
  final AuthService _authService = AuthService();
  final ClassService _classService = ClassService();
  final TeacherService _teacherService = TeacherService();
  final SemesterService _semesterService = SemesterService();
  final MaterialService _materialService = MaterialService();
  final QuizService _quizService = QuizService();

  late TabController _tabController;
  ClassModel? _classModel;
  Teacher? _teacher;
  Semester? _semester;
  List<MaterialModel> _materials = [];
  List<QuizModel> _quizzes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
        
        // Load teacher data
        if (classModel.teacherId.isNotEmpty) {
          final teacher = await _teacherService.getTeacher(classModel.teacherId);
          setState(() => _teacher = teacher);
        }
        
        // Load semester data
        if (classModel.semesterId.isNotEmpty) {
          final semester = await _semesterService.getSemester(classModel.semesterId);
          setState(() => _semester = semester);
        }
        
        // Load materials
        final List<MaterialModel> materials = [];
        for (final materialId in classModel.materialIds) {
          final material = await _materialService.getMaterial(materialId);
          if (material != null) {
            materials.add(material);
          }
        }
        
        // Load quizzes
        final List<QuizModel> quizzes = [];
        for (final quizId in classModel.quizIds) {
          final quiz = await _quizService.getQuiz(quizId);
          if (quiz != null) {
            quizzes.add(quiz);
          }
        }
        
        setState(() {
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
            Tab(text: "Materials", icon: Icon(Icons.menu_book)),
            Tab(text: "Quizzes", icon: Icon(Icons.quiz)),
          ],
        ),
      ),
      drawer: const CommonDrawer(userRole: UserRole.student),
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
            if (_teacher != null) ...[
              Row(
                children: [
                  Icon(Icons.person, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: AppConstants.smallSpacing),
                  Text(
                    "Teacher: ${_teacher!.name}",
                    style: AppFonts.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.smallSpacing),
            ],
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
                Icon(Icons.menu_book, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: AppConstants.smallSpacing),
                Text(
                  "${_materials.length} materials available",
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
                  "${_quizzes.length} quizzes available",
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

  Widget _buildMaterialsTab() {
    if (_materials.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.menu_book, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: AppConstants.mediumSpacing),
            Text(
              "No materials available",
              style: AppFonts.titleLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppConstants.smallSpacing),
            Text(
              "Your teacher hasn't uploaded any materials yet",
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
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppConstants.smallSpacing),
                Text(
                  material.description,
                  style: AppFonts.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppConstants.smallSpacing),
                Text(
                  "Uploaded: ${_formatDate(material.createdAt)}",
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
                MaterialViewerRoute(file: material),
              );
            },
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
              "No quizzes available",
              style: AppFonts.titleLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppConstants.smallSpacing),
            Text(
              "Your teacher hasn't created any quizzes yet",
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
                    Icon(Icons.quiz, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: AppConstants.smallSpacing),
                    Text(
                      "${quiz.questions.length} questions",
                      style: AppFonts.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: AppConstants.mediumSpacing),
                    Icon(Icons.timer, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: AppConstants.smallSpacing),
                    Text(
                      "${quiz.timeLimitMinutes} min",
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
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  

  Future<void> _logout() async {
    await _authService.signOut();
    if (mounted) {
      context.router.replaceAll([const StudentLoginRoute()]);
    }
  }
}


