import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/flows/teacher/widgets/student_card.dart';

@RoutePage()
class StudentListTeacherScreen extends StatelessWidget {
  const StudentListTeacherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final studentService = StudentService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Students"),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              context.router.push( AddStudentRoute());
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Student>>(
        future: studentService.getAllStudents(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Something went wrong."));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final students = snapshot.data!;
          if (students.isEmpty) {
            return const Center(
              child: Text(
                "No students found.\nTap + to add one.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index];

              return StudentCard(
                student: student,
                onEdit: () {
                  context.router.push(
                    AddStudentRoute(studentId: student.id),
                  );
                },
                onDelete: () async {
                  await studentService.deleteStudent(student.id);
                  (context as Element).markNeedsBuild();
                },
              );
            },
          );
        },
      ),
    );
  }
}
