// lib/flows/teacher/students/student_list_teacher_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart';
import 'package:scholar_path/flows/admin/widgets/student_card.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/class_model.dart';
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
  List<Student> _allTeacherStudents = []; // All students across all classes
  List<ClassModel> _teacherClasses = [];
  String? _selectedClassId; // Filter state: null means 'All Classes'
  List<Student> _filteredStudents = [];

  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final user = context.read<AuthService>().firebaseUser;
      if (user == null) throw Exception("Not logged in");

      // 1. Get all classes for this teacher
      final classes = await context.read<ClassService>().getClassesByTeacher(user.uid);

      // 2. Aggregate all student IDs
      final allStudentIds = <String>{};
      for (final cls in classes) {
        allStudentIds.addAll(cls.studentIds);
      }

      // 3. Fetch all student details in parallel
      final studentFutures = allStudentIds.map((id) => context.read<StudentService>().getStudentByIdFuture(id)).toList();
      final students = (await Future.wait(studentFutures)).whereType<Student>().toList();

      if (mounted) {
        setState(() {
          _allTeacherStudents = students..sort((a, b) => a.name.compareTo(b.name));
          _teacherClasses = classes;
          _applyFilter(_selectedClassId); // Apply current filter
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _isLoading = false; _error = "Failed to load data: ${e.toString()}"; });
    }
  }

  void _applyFilter(String? classId) {
    setState(() {
      _selectedClassId = classId;
      if (classId == null) {
        _filteredStudents = _allTeacherStudents;
      } else {
        _filteredStudents = _allTeacherStudents
            .where((s) => s.classIds.contains(classId))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Create dropdown items (including 'All Classes')
    final List<DropdownMenuItem<String>> classDropdownItems = [
      const DropdownMenuItem(value: null, child: Text('All Classes')),
      ..._teacherClasses.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("My Students")),
      drawer: const CommonDrawer(),
      body: Column(
        children: [
          // --- Filter Dropdown ---
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppConstants.screenPadding, vertical: AppConstants.mediumSpacing / 2),
            child: DropdownButtonFormField<String>(
              value: _selectedClassId,
              decoration: InputDecoration(
                labelText: 'Filter by Class',
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppConstants.radius)),
              ),
              items: classDropdownItems,
              onChanged: (String? newValue) => _applyFilter(newValue),
            ),
          ),

          // --- Student List ---
          Expanded(child: _buildBody(theme)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.router.push(AddStudentRoute()), // Navigate to Enrollment Search Hub
        label: const Text('Enroll Student'),
        icon: const Icon(Icons.person_add_alt_1_outlined),
        tooltip: 'Enroll Existing Student',
      ),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_isLoading) return const LoadingIndicator();
    if (_error != null) return Center(child: Text(_error!));

    if (_filteredStudents.isEmpty) {
      return const EmptyStateWidget(
        message: "No students match the current filter or are enrolled in your classes.",
        icon: Icons.people_outline,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
        itemCount: _filteredStudents.length,
        itemBuilder: (context, index) {
          final student = _filteredStudents[index];
          return StudentCard(
            student: student,
            onTap: () {
              context.router.push(StudentPerformanceRoute(studentId: student.id));
            },
            onDelete: null,
          );
        },
      ),
    );
  }
}


