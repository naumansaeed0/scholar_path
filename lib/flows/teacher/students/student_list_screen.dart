// lib/flows/teacher/students/student_list_teacher_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart';
import 'package:scholar_path/flows/admin/widgets/student_card.dart'; // Re-use Admin's StudentCard
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class StudentListTeacherScreen extends StatefulWidget {
  const StudentListTeacherScreen({super.key});

  @override
  State<StudentListTeacherScreen> createState() => _StudentListTeacherScreenState();
}

class _StudentListTeacherScreenState extends State<StudentListTeacherScreen> {
  List<Student> _students = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  /// Fetches all students associated with the logged-in teacher's classes.
  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authService = context.read<AuthService>();
      final classService = context.read<ClassService>();
      final studentService = context.read<StudentService>();
      final user = authService.firebaseUser;

      if (user == null) throw Exception("Not logged in");

      // 1. Get all classes for this teacher
      final classes = await classService.getClassesByTeacher(user.uid);

      // 2. Get all unique student IDs from all those classes
      final allStudentIds = <String>{};
      for (final cls in classes) {
        allStudentIds.addAll(cls.studentIds);
      }

      if (allStudentIds.isEmpty) {
        if (mounted) setState(() => _isLoading = false);
        return; // No students to load
      }

      // 3. Fetch all student details in parallel (uses cache-first futures)
      final studentFutures = allStudentIds
          .map((id) => studentService.getStudentByIdFuture(id))
          .toList();
      final students = await Future.wait(studentFutures);

      if (mounted) {
        setState(() {
          _students = students.whereType<Student>().toList()
            ..sort((a, b) => a.name.compareTo(b.name));
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = "Failed to load students: ${e.toString()}";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Students"),
      ),
      drawer: const CommonDrawer(),
      body: _buildBody(theme),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to AddStudent, which should ideally allow selecting a class
          context.router.push( AddStudentRoute());
        },
        tooltip: 'Add Student',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_isLoading) {
      return const LoadingIndicator();
    }
    if (_error != null) {
      return Center(child: Padding(
          padding: const EdgeInsets.all(AppConstants.screenPadding),
          child: Text(_error!, style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.error))
      ));
    }
    if (_students.isEmpty) {
      return const EmptyStateWidget(
        message: "No students are enrolled in your classes.",
        icon: Icons.people_outline,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
        itemCount: _students.length,
        itemBuilder: (context, index) {
          final student = _students[index];
          // Use the refactored Admin StudentCard
          return StudentCard(
            student: student,
            onTap: () {
              context.router.push(StudentPerformanceRoute(studentId: student.id));
            },
            onDelete: null, // Teachers shouldn't delete students
          );
        },
      ),
    );
  }
}