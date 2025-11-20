// lib/flows/student/classes/student_class_list_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:provider/provider.dart'; // Import Provider
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart'; // Use loading indicator
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/services/auth_service.dart'; // To get current user ID
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/teacher_service.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/widgets/common_drawer.dart'; // Correct path for drawer

// Helper class to hold fetched details
class _ClassDisplayDetails {
  final String teacherName;
  final String semesterName;
  _ClassDisplayDetails({required this.teacherName, required this.semesterName});
}

@RoutePage()
class StudentClassListScreen extends StatefulWidget {
  const StudentClassListScreen({super.key});

  @override
  State<StudentClassListScreen> createState() => _StudentClassListScreenState();
}

class _StudentClassListScreenState extends State<StudentClassListScreen> {
  List<ClassModel> _classes = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Load data after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadClasses();
    });
  }

  Future<void> _loadClasses() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    // Use context.read to access services
    final authService = context.read<AuthService>();
    final classService = context.read<ClassService>();
    final user = authService.firebaseUser;

    if (user == null) {
      // Should not happen if route guards are in place, but handle defensively
      setState(() {
        _isLoading = false;
        _error = "Not logged in.";
      });
      // Optionally redirect: context.router.replace(const LoginRoute());
      return;
    }

    try {
      final classes = await classService.getClassesByStudent(user.uid);
      if (mounted) {
        setState(() {
          _classes = classes;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = "Failed to load classes: ${e.toString()}";
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_error!),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
      debugPrint("❌ Error loading classes: $e");
    }
  }

  /// Fetches Teacher and Semester names using cache-first methods.
  _ClassDisplayDetails _getClassDetails(ClassModel classModel) {
    // Access services synchronously via context.read
    final teacherService = context.read<TeacherService>();
    final semesterService = context.read<SemesterService>();

    final teacher = classModel.teacherId.isNotEmpty
        ? teacherService.getTeacher(classModel.teacherId)
        : null;
    final semester = classModel.semesterId.isNotEmpty
        ? semesterService.getSemester(classModel.semesterId)
        : null;

    return _ClassDisplayDetails(
      teacherName: teacher?.name ?? "N/A",
      semesterName: semester?.name ?? "N/A",
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Classes"),
        // Style comes from AppTheme's appBarTheme
      ),
      // Drawer uses Provider internally now
      drawer: const CommonDrawer(),
      body: _buildBody(theme, textTheme, colorScheme),
    );
  }

  Widget _buildBody(ThemeData theme, TextTheme textTheme, ColorScheme colorScheme) {
    if (_isLoading) {
      return const LoadingIndicator(); // Use refactored widget
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.screenPadding),
          child: Text(_error!, style: textTheme.bodyLarge?.copyWith(color: colorScheme.error)),
        ),
      );
    }

    if (_classes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.screenPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.class_outlined, // Use outline icon
                size: 64,
                color: colorScheme.onSurfaceVariant.withOpacity(0.5), // Use theme color
              ),
              const SizedBox(height: AppConstants.mediumSpacing),
              Text(
                'No Classes Enrolled',
                style: textTheme.titleLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant, // Use theme color
                ),
              ),
              const SizedBox(height: AppConstants.smallSpacing),
              Text(
                'Contact your administrator or teacher to get enrolled.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant.withOpacity(0.7), // Use theme color
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    // Display the list of classes
    return RefreshIndicator(
      onRefresh: _loadClasses,
      color: colorScheme.primary, // Use theme color
      child: ListView.builder(
        padding: const EdgeInsets.all(AppConstants.screenPadding / 2), // Slightly less padding
        itemCount: _classes.length,
        itemBuilder: (context, index) {
          final classModel = _classes[index];
          // Get details synchronously
          final details = _getClassDetails(classModel);

          return Card(
            // Use theme defaults, maybe slight margin adjustment
            margin: const EdgeInsets.symmetric(
                vertical: AppConstants.smallSpacing / 2,
                horizontal: AppConstants.screenPadding / 2
            ),
            // elevation: theme.cardTheme.elevation, // Handled by theme
            // shape: theme.cardTheme.shape, // Handled by theme
            child: ListTile(
              // Use theme padding or adjust
              contentPadding: const EdgeInsets.symmetric(
                vertical: AppConstants.smallSpacing,
                horizontal: AppConstants.mediumSpacing,
              ),
              leading: CircleAvatar(
                backgroundColor: colorScheme.primaryContainer.withOpacity(0.5), // Use theme color
                child: Icon(
                  Icons.class_outlined, // Use outline icon
                  color: colorScheme.primary, // Use theme color
                ),
              ),
              title: Text(
                classModel.name,
                style: textTheme.titleMedium?.copyWith( // Use appropriate style
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1, overflow: TextOverflow.ellipsis,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppConstants.smallSpacing / 2),
                  _buildInfoRow(Icons.person_outline, details.teacherName, theme),
                  const SizedBox(height: AppConstants.smallSpacing / 2),
                  _buildInfoRow(Icons.school_outlined, details.semesterName, theme),
                  const SizedBox(height: AppConstants.smallSpacing / 2),
                  _buildInfoRow(Icons.people_outline, "${classModel.studentIds.length} students", theme),
                ],
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: colorScheme.onSurfaceVariant.withOpacity(0.6), // Use theme color
              ),
              onTap: () {
                // Navigate using AutoRoute
                context.router.push(
                  StudentClassDetailRoute(classId: classModel.id),
                );
              },
            ),
          );
        },
      ),
    );
  }

  /// Helper widget for consistent info rows in the ListTile subtitle.
  Widget _buildInfoRow(IconData icon, String text, ThemeData theme) {
    return Row(
      children: [
        Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant), // Smaller icon
        const SizedBox(width: AppConstants.smallSpacing),
        Expanded( // Allow text to wrap if needed
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith( // Use smaller text
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1, overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}