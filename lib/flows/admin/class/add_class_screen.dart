// flows/admin/class/add_class_screen.dart
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/models/teacher_model.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/services/teacher_service.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:uuid/uuid.dart';

@RoutePage()
class AddClassScreen extends StatefulWidget {
  const AddClassScreen({super.key});
  @override
  State<AddClassScreen> createState() => _AddClassScreenState();
}

class _AddClassScreenState extends State<AddClassScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameC = TextEditingController();
  final ClassService _classService = ClassService();
  final SemesterService _semesterService = SemesterService();
  final TeacherService _teacherService = TeacherService();

  bool _loading = true;
  List<Semester> _semesters = [];
  List<Teacher> _teachers = [];
  Semester? _selectedSemester;
  Teacher? _selectedTeacher;

  @override
  void initState() {
    super.initState();
    _loadRefData();
  }

  Future<void> _loadRefData() async {
    final sem = await _semesterService.getAllSemesters();
    final t = await _teacherService.getAllTeachers();
    if (mounted) {
      setState(() {
        _semesters = sem;
        _teachers = t;
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final newClass = ClassModel(
      id: const Uuid().v4(),
      name: _nameC.text.trim(),
      semesterId: _selectedSemester!.id,
      teacherId: _selectedTeacher!.id,
      studentIds: [],
      quizIds: [],
      materialIds: [],
      createdAt: DateTime.now(),
    );
    await _classService.addClass(newClass);
    if (mounted) context.router.pop();
    if (mounted) context.router.pop();
    if (mounted) context.router.push(const ClassListRoute());

  }

  @override
  void dispose() {
    _nameC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Create Class'),
          backgroundColor: AppColors.primary),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextFormField(
                                controller: _nameC,
                                decoration: const InputDecoration(
                                    labelText: 'Class Name'),
                                validator: (v) => v == null || v.isEmpty
                                    ? 'Enter class name'
                                    : null),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<Semester>(
                                items: _semesters
                                    .map((s) => DropdownMenuItem(
                                        value: s, child: Text(s.name)))
                                    .toList(),
                                onChanged: (v) =>
                                    setState(() => _selectedSemester = v),
                                decoration: const InputDecoration(
                                    labelText: 'Semester')),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<Teacher>(
                                items: _teachers
                                    .map((t) => DropdownMenuItem(
                                        value: t, child: Text(t.name)))
                                    .toList(),
                                onChanged: (v) =>
                                    setState(() => _selectedTeacher = v),
                                decoration: const InputDecoration(
                                    labelText: 'Assign Teacher')),
                            const SizedBox(height: 18),
                            SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                    onPressed: _save,
                                    child: const Text('Save Class'))),
                          ]),
                    )),
              )),
    );
  }
}
