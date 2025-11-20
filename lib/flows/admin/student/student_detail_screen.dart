// lib/flows/admin/student/student_detail_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/services/student_service.dart';

@RoutePage()
class StudentDetailScreen extends StatefulWidget {
  final String studentId;

  const StudentDetailScreen({
    super.key,
    @PathParam('studentId') required this.studentId,
  });

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  Student? _student;
  Semester? _semester;
  List<ClassModel> _classes = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadStudentData());
  }

  Future<void> _loadStudentData() async {
    if (!mounted) return;
    setState(() { _loading = true; _error = null; });

    try {
      final studentService = context.read<StudentService>();
      final semesterService = context.read<SemesterService>();
      final classService = context.read<ClassService>();

      // 1. Get Student
      var student = studentService.getStudentById(widget.studentId);
      if (student == null) throw Exception("Student not found.");

      // 2. Get Semester
      Semester? semester;
      if (student.semesterId.isNotEmpty) {
        semester = semesterService.getSemester(student.semesterId);
      }

      // 3. Get Classes
      List<ClassModel> classes = [];
      if (student.classIds.isNotEmpty) {
        final classFutures = student.classIds
            .map((id) => classService.getClassByIdFuture(id))
            .toList();
        final fetchedClasses = await Future.wait(classFutures);
        classes = fetchedClasses.whereType<ClassModel>().toList();
      }

      if (mounted) {
        // 4. Re-fetch student fresh from cache
        final freshStudent = studentService.getStudentById(widget.studentId);
        setState(() {
          _student = freshStudent;
          _semester = semester;
          _classes = classes;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _loading = false; _error = e.toString(); });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Profile"),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Profile',
            onPressed: _student == null ? null : () {
              context.router.push(EditStudentRoute(studentId: widget.studentId))
                  .then((_) => _loadStudentData());
            },
          ),
        ],
      ),
      body: _loading
          ? const LoadingIndicator()
          : _error != null
          ? Center(child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)))
          : SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(theme),
            Padding(
              padding: const EdgeInsets.all(AppConstants.screenPadding),
              child: Column(
                children: [
                  _buildAcademicCard(theme),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  _buildDetailedInfoCard(theme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 30),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(bottom: BorderSide(color: theme.dividerColor)),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: colorScheme.primaryContainer,
            child: Text(
              _student?.name[0].toUpperCase() ?? "?",
              style: textTheme.displayMedium?.copyWith(color: colorScheme.primary),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _student?.name ?? "Unknown",
            style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            _student?.email ?? "",
            style: textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Chip(
            label: Text(_student?.archived == true ? "Archived" : "Active Student"),
            backgroundColor: _student?.archived == true ? theme.disabledColor.withOpacity(0.2) : AppColors.success.withOpacity(0.2),
            labelStyle: TextStyle(color: _student?.archived == true ? theme.disabledColor : Colors.green[800]),
            side: BorderSide.none,
          ),
        ],
      ),
    );
  }

  Widget _buildAcademicCard(ThemeData theme) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radius)),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.mediumSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Academic Status", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const Divider(),
            _buildInfoRow(Icons.calendar_month_outlined, "Semester", _semester?.name ?? "Not Assigned", theme),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.class_outlined, "Enrolled Classes", "${_classes.length} Classes", theme),
            if (_classes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _classes.map((c) => Chip(
                  label: Text(c.name),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: theme.colorScheme.surfaceVariant.withOpacity(0.5),
                )).toList(),
              )
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedInfoCard(ThemeData theme) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radius)),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.mediumSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("System Information", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const Divider(),
            _buildInfoRow(Icons.calendar_today, "Joined Date", DateFormat.yMMMd().format(_student!.joinedAt), theme),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.fingerprint, "Student ID", _student!.id.substring(0, 8).toUpperCase(), theme), // Shorten ID
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, ThemeData theme) {
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
            ],
          ),
        )
      ],
    );
  }
}