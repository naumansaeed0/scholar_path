// lib/flows/admin/class/add_class_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/validators.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/models/teacher_model.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/services/teacher_service.dart';
import 'package:scholar_path/widgets/common/custom_button.dart';
import 'package:scholar_path/widgets/common/custom_text_field.dart';
import 'package:uuid/uuid.dart';

@RoutePage()
class AddClassScreen extends StatefulWidget {
  const AddClassScreen({super.key});
  @override
  State<AddClassScreen> createState() => _AddClassScreenState();
}

class _AddClassScreenState extends State<AddClassScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  List<Semester> _semesters = [];
  List<Teacher> _teachers = [];
  Semester? _selectedSemester;
  Teacher? _selectedTeacher;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRefData());
  }

  Future<void> _loadRefData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        context.read<SemesterService>().getAllSemesters(),
        context.read<TeacherService>().getAllTeachers(),
      ]);
      if (mounted) {
        setState(() {
          _semesters = results[0] as List<Semester>;
          _teachers = results[1] as List<Teacher>;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSemester == null || _selectedTeacher == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select Semester and Teacher"), backgroundColor: Colors.red));
      return;
    }
    setState(() => _isSaving = true);

    try {
      final newClass = ClassModel(
        id: const Uuid().v4(),
        name: _nameController.text.trim(),
        semesterId: _selectedSemester!.id,
        teacherId: _selectedTeacher!.id,
        studentIds: [],
        quizIds: [],
        materialIds: [],
        createdAt: DateTime.now(),
      );
      await context.read<ClassService>().addClass(newClass);
      if (mounted) context.router.pop();
    } catch (e) {
      debugPrint("Error saving class: $e");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create New Class')),
      body: _isLoading
          ? const LoadingIndicator()
          : SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.mediumSpacing),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomTextField(
                    controller: _nameController,
                    label: 'Class Name',
                    icon: Icons.class_,
                    validator: Validators.validateName,
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  DropdownButtonFormField<Semester>(
                    decoration: const InputDecoration(labelText: "Semester", prefixIcon: Icon(Icons.calendar_today)),
                    items: _semesters.map((s) => DropdownMenuItem(value: s, child: Text(s.name))).toList(),
                    onChanged: (v) => setState(() => _selectedSemester = v),
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  DropdownButtonFormField<Teacher>(
                    decoration: const InputDecoration(labelText: "Teacher", prefixIcon: Icon(Icons.person)),
                    items: _teachers.map((t) => DropdownMenuItem(value: t, child: Text(t.name))).toList(),
                    onChanged: (v) => setState(() => _selectedTeacher = v),
                  ),
                  const SizedBox(height: AppConstants.largeSpacing),
                  CustomButton(text: "Save Class", onPressed: _save, isLoading: _isSaving, leadingIcon: Icons.save),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}