// lib/flows/admin/student/edit_student_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/validators.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/widgets/common/custom_button.dart';
import 'package:scholar_path/widgets/common/custom_text_field.dart';

@RoutePage()
class EditStudentScreen extends StatefulWidget {
  final String studentId;

  const EditStudentScreen({
    super.key,
    @PathParam('studentId') required this.studentId,
  });

  @override
  State<EditStudentScreen> createState() => _EditStudentScreenState();
}

class _EditStudentScreenState extends State<EditStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();

  Student? _student;
  // (We keep these lists if you want to add class/semester editing later)
  List<Semester> _semesters = [];
  List<ClassModel> _classes = [];

  bool _loading = true;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() { _loading = true; _error = null; });

    try {
      final studentService = context.read<StudentService>();
      // Fetch other services if you plan to edit semester/classes
      // final semesterService = context.read<SemesterService>();

      final student = studentService.getStudentById(widget.studentId);

      if (mounted) {
        setState(() {
          _student = student;
          if (student != null) {
            _nameController.text = student.name;
            _emailController.text = student.email;
          } else {
            _error = "Student not found";
          }
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _loading = false; _error = e.toString(); });
    }
  }

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final studentService = context.read<StudentService>();

      final updatedStudent = _student!.copyWith(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        // Add semester/class update logic here if UI supports it
      );

      await studentService.updateStudent(updatedStudent);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Student updated successfully"), backgroundColor: AppColors.success)
        );
        context.router.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to update: $e"), backgroundColor: Theme.of(context).colorScheme.error)
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Student"),
      ),
      body: _loading
          ? const LoadingIndicator()
          : _error != null
          ? Center(child: Text(_error!, style: TextStyle(color: colorScheme.error)))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Header Text ---
            Text(
              "Update Information",
              style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary
              ),
            ),
            const SizedBox(height: AppConstants.smallSpacing),
            Text(
              "Modify the student's personal details below.",
              style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppConstants.largeSpacing),

            // --- Form Card ---
            Card(
              elevation: theme.cardTheme.elevation,
              shape: theme.cardTheme.shape,
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.mediumSpacing),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      CustomTextField(
                        controller: _nameController,
                        label: "Full Name",
                        icon: Icons.person_outline,
                        validator: Validators.validateName,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: AppConstants.mediumSpacing),
                      CustomTextField(
                        controller: _emailController,
                        label: "Email Address",
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.validateEmail,
                        textInputAction: TextInputAction.done,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppConstants.largeSpacing),

            // --- Action Buttons ---
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.router.pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radius)),
                    ),
                    child: const Text("Cancel"),
                  ),
                ),
                const SizedBox(width: AppConstants.mediumSpacing),
                Expanded(
                  child: CustomButton(
                    text: "Save Changes",
                    isLoading: _isSaving,
                    onPressed: _saveStudent,
                    leadingIcon: Icons.save_outlined,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}