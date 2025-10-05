import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/semester_service.dart';

@RoutePage()
class TeacherClassListScreen extends StatefulWidget {
  const TeacherClassListScreen({super.key});

  @override
  State<TeacherClassListScreen> createState() => _TeacherClassListScreenState();
}

class _TeacherClassListScreenState extends State<TeacherClassListScreen> {
  final AuthService _authService = AuthService();
  final ClassService _classService = ClassService();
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
        final classes = await _classService.getClassesByTeacher(user.uid);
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
      drawer: _buildDrawer(context),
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
                        'No classes assigned',
                        style: AppFonts.titleLarge.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppConstants.smallSpacing),
                      Text(
                        'Contact your administrator to get assigned to classes',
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
                        future: _getSemesterName(classModel.semesterId),
                        builder: (context, AsyncSnapshot<String> snapshot) {
                          final semesterName = snapshot.data ?? "Loading...";
                          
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
                                  const SizedBox(height: AppConstants.smallSpacing),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.menu_book,
                                        size: 16,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: AppConstants.smallSpacing),
                                      Text(
                                        "${classModel.materialIds.length} materials",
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
                                        Icons.quiz,
                                        size: 16,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: AppConstants.smallSpacing),
                                      Text(
                                        "${classModel.quizIds.length} quizzes",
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
                                  TeacherClassDetailRoute(classId: classModel.id),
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

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: AppColors.primary),
            child: Row(
              children: [
                Icon(Icons.person, size: 50, color: Colors.white),
                SizedBox(width: 12),
                Text(
                  "Teacher Panel",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard, color: AppColors.primary),
            title: const Text("Dashboard"),
            onTap: () {
              Navigator.pop(context);
              context.router.replaceAll([const TeacherDashboardRoute()]);
            },
          ),
          ListTile(
            leading: const Icon(Icons.class_, color: AppColors.primary),
            title: const Text("My Classes"),
            onTap: () {
              Navigator.pop(context);
              context.router.push(const TeacherClassListRoute());
            },
          ),
          ListTile(
            leading: const Icon(Icons.menu_book, color: AppColors.primary),
            title: const Text("Materials"),
            onTap: () {
              Navigator.pop(context);
              context.router.push(const MaterialListRoute());
            },
          ),
          ListTile(
            leading: const Icon(Icons.quiz, color: AppColors.primary),
            title: const Text("Quizzes"),
            onTap: () {
              Navigator.pop(context);
              context.router.push(const QuizListTeacherRoute());
            },
          ),
          ListTile(
            leading: const Icon(Icons.people, color: AppColors.primary),
            title: const Text("Students"),
            onTap: () {
              Navigator.pop(context);
              context.router.push(const StudentListTeacherRoute());
            },
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings, color: AppColors.primary),
            title: const Text("Settings"),
            onTap: () {
              Navigator.pop(context);
              context.router.push(const TeacherSettingsRoute());
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout", style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              _logout();
            },
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    await _authService.signOut();
    if (mounted) {
      context.router.replaceAll([const TeacherLoginRoute()]);
    }
  }
}



