import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/widgets/common_drawer.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/teacher_model.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/teacher_service.dart';
import 'package:scholar_path/services/semester_service.dart';

@RoutePage()
class StudentClassListScreen extends StatefulWidget {
  const StudentClassListScreen({super.key});

  @override
  State<StudentClassListScreen> createState() => _StudentClassListScreenState();
}

class _StudentClassListScreenState extends State<StudentClassListScreen> {
  final AuthService _authService = AuthService();
  final ClassService _classService = ClassService();
  final TeacherService _teacherService = TeacherService();
  final SemesterService _semesterService = SemesterService();

  List<ClassModel> _classes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  Future<void> _loadClasses() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        final classes = await _classService.getClassesByStudent(user.uid);
        setState(() {
          _classes = classes;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading classes: $e");
      setState(() => _loading = false);
    }
  }

  Future<String> _getTeacherName(String teacherId) async {
    if (teacherId.isEmpty) return "Not Assigned";
    final teacher = await _teacherService.getTeacher(teacherId);
    return teacher?.name ?? "Not Assigned";
  }

  Future<String> _getSemesterName(String semesterId) async {
    if (semesterId.isEmpty) return "Not Assigned";
    final semester = await _semesterService.getSemester(semesterId);
    return semester?.name ?? "Not Assigned";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Classes"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const CommonDrawer(userRole: UserRole.student),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _classes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.class_,
                        size: 64,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(height: AppConstants.mediumSpacing),
                      Text(
                        'No classes enrolled',
                        style: AppFonts.titleLarge.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppConstants.smallSpacing),
                      Text(
                        'Contact your administrator to get enrolled in classes',
                        style: AppFonts.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadClasses,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppConstants.screenPadding),
                    itemCount: _classes.length,
                    itemBuilder: (context, index) {
                      final classModel = _classes[index];
                      return FutureBuilder(
                        future: Future.wait([
                          _getTeacherName(classModel.teacherId),
                          _getSemesterName(classModel.semesterId),
                        ]),
                        builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
                          final teacherName = snapshot.data?[0] ?? "Loading...";
                          final semesterName = snapshot.data?[1] ?? "Loading...";
                          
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
                                child: Icon(
                                  Icons.class_,
                                  color: AppColors.primary,
                                ),
                              ),
                              title: Text(
                                classModel.name,
                                style: AppFonts.bodyLarge.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: AppConstants.smallSpacing),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.person,
                                        size: 16,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: AppConstants.smallSpacing),
                                      Text(
                                        teacherName,
                                        style: AppFonts.bodyMedium.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppConstants.smallSpacing),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.school,
                                        size: 16,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: AppConstants.smallSpacing),
                                      Text(
                                        semesterName,
                                        style: AppFonts.bodyMedium.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppConstants.smallSpacing),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.people,
                                        size: 16,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: AppConstants.smallSpacing),
                                      Text(
                                        "${classModel.studentIds.length} students",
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
                                  StudentClassDetailRoute(classId: classModel.id),
                                );
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
    );
  }

  

  Future<void> _logout() async {
    await _authService.signOut();
    if (mounted) {
      context.router.replaceAll([const StudentLoginRoute()]);
    }
  }
}


