// lib/flows/teacher/students/add_student_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/core/validators.dart';
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart';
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
  // Keeping studentId for consistency, although primary function is enrollment
  final String? studentId;
  const AddStudentScreen({super.key, this.studentId});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final TextEditingController _searchController = TextEditingController();
  final _formKey = GlobalKey<FormState>(); // Used only if editing existing data

  List<ClassModel> _teacherClasses = [];
  ClassModel? _selectedClass;

  List<Student> _allRegisteredStudents = []; // All students on platform
  List<Student> _searchResults = []; // The list currently displayed

  bool _isLoading = false; // Saving/Enrolling state
  bool _isLoadingData = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitialData());
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    if (!mounted) return;
    setState(() => _isLoadingData = true);

    try {
      final user = context.read<AuthService>().firebaseUser;
      if (user == null) throw Exception("Not logged in");

      final results = await Future.wait([
        context.read<ClassService>().getClassesByTeacher(user.uid),
        context.read<StudentService>().getAllStudents(),
      ]);

      if (mounted) {
        setState(() {
          _teacherClasses = results[0] as List<ClassModel>;
          _allRegisteredStudents = (results[1] as List<Student>)
            ..sort((a, b) => a.name.compareTo(b.name));

          // Default select first class
          if (_teacherClasses.isNotEmpty) {
            _selectedClass = _teacherClasses.first;
          }
          _isLoadingData = false;
        });
        _onSearchChanged(); // Initial call to populate list with ALL available students
      }
    } catch (e) {
      debugPrint("Error loading enrollment data: $e");
      if (mounted) setState(() => _isLoadingData = false);
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase().trim();
    final selectedClassId = _selectedClass?.id;

    if (!mounted) return;

    setState(() {
      _searchResults = _allRegisteredStudents.where((s) {
        final alreadyEnrolled = selectedClassId?.isNotEmpty == true &&
            s.classIds.contains(selectedClassId);

        // 1. Must NOT be already enrolled in the selected class
        // 2. Must match the query OR the query must be empty (to show all)
        final matchesQuery = query.isEmpty ||
            s.email.toLowerCase().contains(query) ||
            s.name.toLowerCase().contains(query);

        return !alreadyEnrolled && matchesQuery;
      }).toList();
    });
  }

  Future<void> _enrollStudent(Student student) async {
    if (_selectedClass == null) return;
    setState(() => _isLoading = true);

    try {
      final classService = context.read<ClassService>();
      final studentService = context.read<StudentService>();

      // 1. Update Class (Add studentId)
      final updatedClass = _selectedClass!
          .copyWith(studentIds: [..._selectedClass!.studentIds, student.id]);
      await classService.updateClass(updatedClass);

      // 2. Update Student (Add classId to student's record)
      final updatedStudent =
          student.copyWith(classIds: [...student.classIds, _selectedClass!.id]);
      await studentService.updateStudent(updatedStudent);

      if (mounted) {
        _showFeedback("Enrolled ${student.name} in ${_selectedClass!.name}",
            isError: false);
        // Refresh the local state and clear search results
        _loadInitialData(); // Re-load data to ensure consistency and refresh available students/classes
        _searchController.clear();
      }
    } catch (e) {
      _showFeedback("Error enrolling student: ${e.toString()}", isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showFeedback(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? Theme.of(context).colorScheme.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Enroll Student")),
      body: _isLoadingData
          ? const LoadingIndicator()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // --- 1. Class Selector & Search Bar ---
                Container(
                  padding: const EdgeInsets.all(AppConstants.mediumSpacing),
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceVariant
                      .withOpacity(0.3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Class Dropdown
                      DropdownButtonFormField<ClassModel?>(
                        value: _selectedClass,
                        decoration:
                            const InputDecoration(labelText: "Select Class"),
                        items: _teacherClasses
                            .map((c) =>
                                DropdownMenuItem(value: c, child: Text(c.name)))
                            .toList(),
                        onChanged: (val) {
                          setState(() => _selectedClass = val);
                          _onSearchChanged(); // Re-filter list immediately
                        },
                      ),
                      const SizedBox(height: AppConstants.mediumSpacing),
                      // Search Bar
                      CustomTextField(
                        controller: _searchController,
                        label: "Search by Email or Name",
                        icon: Icons.search,
                        textInputAction: TextInputAction.search,
                        hint: "Search by mail",
                      ),
                    ],
                  ),
                ),

                // --- 2. Results List ---
                Expanded(
                  child: _buildResultsList(Theme.of(context)),
                ),
              ],
            ),
    );
  }

  Widget _buildResultsList(ThemeData theme) {
    if (_selectedClass == null) {
      return Center(
          child: Text("Please select a class to search for students."));
    }

    if (_isLoadingData) return const LoadingIndicator();

    final studentsEnrolled = _selectedClass!.studentIds.length;

    if (_allRegisteredStudents.isEmpty) {
      return const Center(
          child: EmptyStateWidget(
              message: "No registered students found on platform.",
              icon: Icons.person_off));
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Text(
          _searchController.text.isNotEmpty
              ? "No students matching your search query available for enrollment in ${_selectedClass!.name}."
              : "All ${_allRegisteredStudents.length} registered students are already enrolled in this class.",
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final student = _searchResults[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(student.name),
            subtitle: Text(student.email),
            trailing: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : IconButton(
                    icon:
                        const Icon(Icons.person_add_alt_1, color: Colors.green),
                    onPressed:
                        _isLoading ? null : () => _enrollStudent(student),
                    tooltip: "Enroll",
                  ),
          ),
        );
      },
    );
  }
}
