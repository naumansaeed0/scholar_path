// lib/flows/admin/student/student_list_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart';
import 'package:scholar_path/flows/admin/widgets/student_card.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  List<Student> _students = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final students = await context.read<StudentService>().getAllStudents();
      if (mounted) {
        setState(() {
          _students = students;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Students"),
      ),
      drawer: const CommonDrawer(),
      body: _isLoading
          ? const LoadingIndicator()
          : _students.isEmpty
              ? const EmptyStateWidget(
                  message: "No students found.", icon: Icons.people_outline)
              : ListView.builder(
                  padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
                  itemCount: _students.length,
                  itemBuilder: (context, index) {
                    final student = _students[index];
                    return StudentCard(
                      student: student,
                      onTap: () => context.router
                          .push(StudentDetailRoute(studentId: student.id)),
                      onDelete: () async {
                        // TODO: Add delete confirmation dialog
                        await context
                            .read<StudentService>()
                            .deleteStudent(student.id);
                        _loadData();
                      },
                    );
                  },
                ),
    );
  }
}
