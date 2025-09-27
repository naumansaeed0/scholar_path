// flows/admin/class/class_list_screen.dart
import 'package:auto_route/auto_route.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/services/teacher_service.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';

@RoutePage()
class ClassListScreen extends StatelessWidget {
  const ClassListScreen({super.key});

  Future<String> _getSemesterName(String semesterId) async {
    if (semesterId.isEmpty) return "Not Assigned";
    final semester = await SemesterService().getSemester(semesterId);
    return semester?.name ?? "Not Assigned";
  }

  Future<String> _getTeacherName(String teacherId) async {
    if (teacherId.isEmpty) return "Not Assigned";
    final teacher = await TeacherService().getTeacher(teacherId);
    return teacher?.name ?? "Not Assigned";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Classes'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.router.push(const AddClassRoute()),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: ClassService().getAllClassesStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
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
                    'No classes found',
                    style: AppFonts.titleLarge.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppConstants.smallSpacing),
                  Text(
                    'Create your first class to get started',
                    style: AppFonts.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }
          
          final classes = snapshot.data!.docs
              .map((doc) => ClassModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
              .toList()
            ..sort((a, b) => a.name.compareTo(b.name));
          
          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.screenPadding),
            itemCount: classes.length,
            itemBuilder: (context, index) {
              final classModel = classes[index];
              return FutureBuilder(
                future: Future.wait([
                  _getSemesterName(classModel.semesterId),
                  _getTeacherName(classModel.teacherId),
                ]),
                builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
                  if (!snapshot.hasData) {
                    return const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: LinearProgressIndicator(),
                    );
                  }
                  
                  final semesterName = snapshot.data![0] as String;
                  final teacherName = snapshot.data![1] as String;
                  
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
                                Icons.person,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: AppConstants.smallSpacing),
                              Expanded(
                                child: Text(
                                  teacherName,
                                  style: AppFonts.bodyMedium.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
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
                        // TODO: Navigate to class detail screen
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Class details for ${classModel.name}"),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
