// lib/flows/teacher/students/add_student_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/validators.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/widgets/common/custom_button.dart';
import 'package:scholar_path/widgets/common/custom_text_field.dart';
import 'package:uuid/uuid.dart';

@RoutePage()
class AddStudentScreen extends StatefulWidget {
  final String? studentId;
  const AddStudentScreen({super.key, this.studentId});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();

  bool _isLoading = false;
  bool _isLoadingData = true;
  Student? _editingStudent;

  // Logic to handle class assignment
  List<ClassModel> _teacherClasses = [];
  ClassModel? _selectedClass;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    if (!mounted) return;
    setState(() => _isLoadingData = true);

    try {
      final authService = context.read<AuthService>();
      final classService = context.read<ClassService>();
      final studentService = context.read<StudentService>();
      final user = authService.firebaseUser;

      if (user == null) throw Exception("Not logged in");

      final results = await Future.wait([
        classService.getClassesByTeacher(user.uid),
        studentService.getAllStudents(), // To find existing students to enroll
      ]);

      if (mounted) {
        setState(() {
          _teacherClasses = results[0] as List<ClassModel>;
          List<Student> allStudents = results[1] as List<Student>;

          // Default to first class if available
          if (_teacherClasses.isNotEmpty) {
            _selectedClass = _teacherClasses.first;
          }

          // If editing specific student
          if (widget.studentId != null) {
            try {
              _editingStudent = allStudents.firstWhere((s) => s.id == widget.studentId);
              _nameController.text = _editingStudent!.name;
              _emailController.text = _editingStudent!.email;
            } catch (_) {}
          }
          _isLoadingData = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading data: $e");
      if (mounted) setState(() => _isLoadingData = false);
    }
  }

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return;

    // Ensure a class is selected
    if (_selectedClass == null && _teacherClasses.isNotEmpty) {
      _showFeedback("Please select a class for this student.", isError: true);
      return;
    }

    setState(() => _isLoading = true);

    final studentService = context.read<StudentService>();
    final classService = context.read<ClassService>();
    final isEditing = _editingStudent != null;

    try {
      String studentId;

      if (isEditing) {
        studentId = _editingStudent!.id;
        final updatedStudent = _editingStudent!.copyWith(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
        );
        await studentService.updateStudent(updatedStudent);
      } else {
        // Create new student
        studentId = const Uuid().v4();
        final newStudent = Student(
          id: studentId,
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          joinedAt: DateTime.now(),
          classIds: _selectedClass != null ? [_selectedClass!.id] : [],
          semesterId: '',
        );
        await studentService.addStudent(newStudent);
      }

      // --- THIS IS THE CRITICAL FIX ---
      if (_selectedClass != null) {
        final currentClass = _selectedClass!;
        // Only update if student not already in class
        if (!currentClass.studentIds.contains(studentId)) {
          final updatedClass = currentClass.copyWith(
              studentIds: [...currentClass.studentIds, studentId]
          );

          await classService.updateClass(updatedClass);

          // FIX: Update the list of classes in the UI so the Dropdown doesn't crash
          if (mounted) {
            setState(() {
              final index = _teacherClasses.indexWhere((c) => c.id == updatedClass.id);
              if (index != -1) {
                _teacherClasses[index] = updatedClass;
              }
              _selectedClass = updatedClass;
            });
          }
        }
      }
      // ---------------------------------

      if (mounted) {
        _showFeedback(isEditing ? "Student updated" : "Student enrolled", isError: false);
        context.router.pop();
      }
    } catch (e) {
      _showFeedback("Error: ${e.toString()}", isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showFeedback(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.studentId != null;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Student" : "Add & Enroll Student"),
      ),
      body: _isLoadingData
          ? const LoadingIndicator()
          : SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Card(
          elevation: theme.cardTheme.elevation,
          shape: theme.cardTheme.shape,
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.mediumSpacing),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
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

                  const SizedBox(height: AppConstants.mediumSpacing),

                  // --- Class Selector ---
                  if (_teacherClasses.isNotEmpty)
                    DropdownButtonFormField<ClassModel?>(
                      value: _selectedClass,
                      decoration: const InputDecoration(
                        labelText: "Enroll in Class",
                        prefixIcon: Icon(Icons.class_outlined),
                        border: OutlineInputBorder(),
                      ),
                      items: _teacherClasses.map((c) => DropdownMenuItem(
                        value: c,
                        child: Text(c.name),
                      )).toList(),
                      onChanged: (val) => setState(() => _selectedClass = val),
                      validator: (val) => val == null ? "Please select a class" : null,
                    ),

                  const SizedBox(height: AppConstants.largeSpacing * 1.5),
                  CustomButton(
                    text: isEditing ? "Update Student" : "Enroll Student",
                    isLoading: _isLoading,
                    onPressed: _saveStudent,
                    leadingIcon: isEditing ? Icons.save_outlined : Icons.person_add_alt_1,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}