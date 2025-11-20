// lib/flows/teacher/classes/teacher_class_list_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/class_card.dart'; // Reuse admin widget
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class TeacherClassListScreen extends StatefulWidget {
  const TeacherClassListScreen({super.key});

  @override
  State<TeacherClassListScreen> createState() => _TeacherClassListScreenState();
}

class _TeacherClassListScreenState extends State<TeacherClassListScreen> {
  // Store lookups to prevent N+1 queries
  List<Semester> _semesters = [];
  bool _isLoadingLookups = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDependencies();
    });
  }

  /// Fetches all semesters ONCE for fast lookups.
  Future<void> _loadDependencies() async {
    if (!mounted) return;
    setState(() => _isLoadingLookups = true);

    try {
      final semesterService = context.read<SemesterService>();
      final semesters = await semesterService.getAllSemesters();
      if (mounted) {
        setState(() {
          _semesters = semesters;
          _isLoadingLookups = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingLookups = false;
          _error = "Failed to load semester data: $e";
        });
      }
    }
  }

  /// Synchronous lookup from state
  String _getSemesterName(String semesterId) {
    if (semesterId.isEmpty) return "N/A";
    try {
      return _semesters.firstWhere((s) => s.id == semesterId).name;
    } catch (e) {
      return "Not Found";
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authService = context.read<AuthService>();
    final classService = context.read<ClassService>();
    final teacherId = authService.firebaseUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Classes"),
        // Style from theme
      ),
      drawer: const CommonDrawer(), // Refactored drawer
      body: (teacherId == null)
          ? const Center(child: Text("Not logged in."))
          : _isLoadingLookups
          ? const LoadingIndicator()
          : _error != null
          ? Center(child: Text(_error!))
          : StreamBuilder<List<ClassModel>>(
        stream: classService.getClassesByTeacherStream(teacherId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator();
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const EmptyStateWidget(
              message: "You are not assigned to any classes.",
              icon: Icons.class_outlined,
            );
          }

          final classes = snapshot.data!
            ..sort((a, b) => a.name.compareTo(b.name));

          return RefreshIndicator(
            onRefresh: _loadDependencies, // Also refresh lookups
            child: ListView.builder(
              padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
              itemCount: classes.length,
              itemBuilder: (context, index) {
                final classModel = classes[index];
                // --- PERFORMANCE FIX: Synchronous lookups ---
                final semesterName = _getSemesterName(classModel.semesterId);

                return ClassCard(
                  classData: classModel,
                  semesterName: semesterName,
                  teacherName: authService.appUser?.name ?? "Me", // Use logged-in teacher's name
                  onTap: () {
                    context.router.push(
                      TeacherClassDetailRoute(classId: classModel.id),
                    );
                  },
                  // onDelete is null (teachers can't delete classes)
                );
              },
            ),
          );
        },
      ),
    );
  }
}