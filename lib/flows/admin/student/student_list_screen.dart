import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/core/routes/app_router.dart';

@RoutePage()
class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final StudentService _studentService = StudentService();
  final SemesterService _semesterService = SemesterService();
  final ClassService _classService = ClassService();

  late Future<List<Student>> _studentsFuture;

  @override
  void initState() {
    super.initState();
    _studentsFuture = _studentService.getAllStudents();
  }

  Future<String> _getSemesterName(String semesterId) async {
    if (semesterId.isEmpty) return "Not Assigned";
    final sem = await _semesterService.getSemester(semesterId);
    return sem?.name ?? "Not Assigned";
  }

  Future<List<String>> _getClassNames(List<String> classIds) async {
    if (classIds.isEmpty) return ["No Classes"];
    final List<String> names = [];
    for (final id in classIds) {
      final cls = await _classService.getClass(id);
      if (cls != null) names.add(cls.name);
    }
    return names.isEmpty ? ["No Classes"] : names;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Students"),
        backgroundColor: AppColors.primary,
      ),
      body: FutureBuilder<List<Student>>(
        future: _studentsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text("Error: ${snapshot.error}"),
            );
          }
          final students = snapshot.data ?? [];
          if (students.isEmpty) {
            return const Center(
              child: Text("No students found."),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.screenPadding),
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index];
              return FutureBuilder(
                future: Future.wait([
                  _getSemesterName(student.semesterId),
                  _getClassNames(student.classIds),
                ]),
                builder: (context, AsyncSnapshot<List<dynamic>> snap) {
                  if (!snap.hasData) {
                    return const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: LinearProgressIndicator(),
                    );
                  }
                  final semesterName = snap.data![0] as String;
                  final classNames = snap.data![1] as List<String>;

                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListTile(
                      onTap: () {
                        context.router.push(
                          StudentDetailRoute(studentId: student.id),
                        );
                      },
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
                          Text(student.email,
                              style: AppFonts.bodyMedium.copyWith(
                                  color: AppColors.textSecondary)),
                          const SizedBox(height: 4),
                          Text("Semester: $semesterName",
                              style: AppFonts.bodySmall),
                          Text("Classes: ${classNames.join(", ")}",
                              style: AppFonts.bodySmall),
                        ],
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios,
                          size: 16, color: AppColors.textSecondary),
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
