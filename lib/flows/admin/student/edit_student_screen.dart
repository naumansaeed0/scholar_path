import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/core/validators.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/services/class_service.dart';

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
  
  final StudentService _studentService = StudentService();
  final SemesterService _semesterService = SemesterService();
  final ClassService _classService = ClassService();

  Student? _student;
  List<Semester> _semesters = [];
  List<ClassModel> _classes = [];
  String? _selectedSemesterId;
  List<String> _selectedClassIds = [];
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final student = await _studentService.getStudentById(widget.studentId);
      final semesters = await _semesterService.getAllSemesters();
      final classes = await _classService.getAllClasses();

      if (student != null) {
        setState(() {
          _student = student;
          _nameController.text = student.name;
          _emailController.text = student.email;
          _selectedSemesterId = student.semesterId;
          _selectedClassIds = List.from(student.classIds);
          _semesters = semesters;
          _classes = classes;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading data: $e");
      setState(() => _loading = false);
    }
  }

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSemesterId == null) {
      _showError("Please select a semester");
      return;
    }

    setState(() => _saving = true);

    try {
      final updatedStudent = _student!.copyWith(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        semesterId: _selectedSemesterId!,
        classIds: _selectedClassIds,
      );

      await _studentService.updateStudent(updatedStudent);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Student updated successfully"),
            backgroundColor: Colors.green,
          ),
        );
        context.router.pop();
        context.router.pop();
        context.router.pop();
        context.router.push(const StudentListRoute());
      }
    } catch (e) {
      _showError("Failed to update student: ${e.toString()}");
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Student"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _saving ? null : _saveStudent,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    "Save",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _student == null
              ? const Center(child: Text("Student not found"))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(AppConstants.screenPadding),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildProfileSection(),
                        const SizedBox(height: AppConstants.mediumSpacing),
                        _buildSemesterSection(),
                        const SizedBox(height: AppConstants.mediumSpacing),
                        _buildClassesSection(),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildProfileSection() {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Profile Information",
              style: AppFonts.titleLarge.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Full Name",
                prefixIcon: Icon(Icons.person, color: AppColors.primary),
                border: OutlineInputBorder(),
              ),
              validator: Validators.validateName,
            ),
            const SizedBox(height: AppConstants.itemSpacing),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: "Email Address",
                prefixIcon: Icon(Icons.email, color: AppColors.primary),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: Validators.validateEmail,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSemesterSection() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ... (Text and SizedBox)
          DropdownButtonFormField<String>(
            value: _selectedSemesterId?.isEmpty ?? true ? null : _selectedSemesterId,
            decoration: const InputDecoration(
              labelText: "Select Semester",
              prefixIcon: Icon(Icons.school, color: AppColors.primary),
              border: OutlineInputBorder(),
            ),
            items: [
              // Null option for unassigned
              const DropdownMenuItem<String>(
                value: null,
                child: Text("None (Unassigned)"),
              ),
              // Map semester items
              ..._semesters.map((semester) {
                return DropdownMenuItem<String>(
                  value: semester.id,
                  child: Text(semester.name),
                );
              }),
            ],
            onChanged: (value) {
              setState(() => _selectedSemesterId = value);
            },
            validator: (value) => value == null ? "Please select a semester" : null,
          ),
        ],
      ),
    );
  }

  Widget _buildClassesSection() {
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Class Enrollment",
              style: AppFonts.titleLarge.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            Text(
              "Select classes to enroll this student:",
              style: AppFonts.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppConstants.itemSpacing),
            ...(_classes.map((classModel) => CheckboxListTile(
                  title: Text(classModel.name),
                  subtitle: Text("${classModel.studentIds.length} students enrolled"),
                  value: _selectedClassIds.contains(classModel.id),
                  onChanged: (bool? value) {
                    setState(() {
                      if (value == true) {
                        _selectedClassIds.add(classModel.id);
                      } else {
                        _selectedClassIds.remove(classModel.id);
                      }
                    });
                  },
                  activeColor: AppColors.primary,
                ))),
            if (_classes.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppConstants.itemSpacing),
                child: Text(
                  "No classes available",
                  style: AppFonts.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }
}
