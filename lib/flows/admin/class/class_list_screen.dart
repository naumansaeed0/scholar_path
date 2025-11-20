// lib/flows/admin/class/class_list_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/class_card.dart';
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/models/teacher_model.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/services/teacher_service.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class ClassListScreen extends StatefulWidget {
  const ClassListScreen({super.key});

  @override
  State<ClassListScreen> createState() => _ClassListScreenState();
}

class _ClassListScreenState extends State<ClassListScreen> {
  // Lookups to prevent N+1 queries
  List<Semester> _semesters = [];
  List<Teacher> _teachers = [];
  bool _isLoadingLookups = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDependencies());
  }

  Future<void> _loadDependencies() async {
    if (!mounted) return;
    setState(() => _isLoadingLookups = true);

    try {
      final results = await Future.wait([
        context.read<SemesterService>().getAllSemesters(),
        context.read<TeacherService>().getAllTeachers(),
      ]);

      if (mounted) {
        setState(() {
          _semesters = results[0] as List<Semester>;
          _teachers = results[1] as List<Teacher>;
          _isLoadingLookups = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingLookups = false);
      debugPrint("Error loading dependencies: $e");
    }
  }

  String _getSemesterName(String id) {
    try { return _semesters.firstWhere((s) => s.id == id).name; }
    catch (_) { return "N/A"; }
  }

  String _getTeacherName(String id) {
    try { return _teachers.firstWhere((t) => t.id == id).name; }
    catch (_) { return "N/A"; }
  }

  @override
  Widget build(BuildContext context) {
    final classService = context.read<ClassService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Classes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => context.router.push(const AddClassRoute()),
          ),
        ],
      ),
      drawer: const CommonDrawer(),
      body: _isLoadingLookups
          ? const LoadingIndicator()
          : StreamBuilder<List<ClassModel>>(
        stream: classService.getAllClassesStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingIndicator();
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const EmptyStateWidget(message: "No classes found.", icon: Icons.class_outlined);
          }

          final classes = snapshot.data!..sort((a, b) => a.name.compareTo(b.name));

          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
            itemCount: classes.length,
            itemBuilder: (context, index) {
              final classModel = classes[index];
              return ClassCard(
                classData: classModel,
                semesterName: _getSemesterName(classModel.semesterId),
                teacherName: _getTeacherName(classModel.teacherId),
                onTap: () {}, // Optional detail view
                onDelete: () async {
                  // TODO: Add confirmation
                  await classService.deleteClass(classModel.id);
                },
              );
            },
          );
        },
      ),
    );
  }
}