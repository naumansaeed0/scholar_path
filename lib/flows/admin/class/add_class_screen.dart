import 'package:auto_route/auto_route.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/models/teacher_model.dart';
import 'package:scholar_path/models/semester_model.dart';

@RoutePage()
class AddClassScreen extends StatefulWidget {
  final String? classId; // null means add, not edit

  const AddClassScreen({super.key, this.classId});

  @override
  State<AddClassScreen> createState() => _AddClassScreenState();
}

class _AddClassScreenState extends State<AddClassScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  String? _selectedTeacherId;
  String? _selectedSemesterId;
  String? _selectedSemesterName;

  final _classService = ClassService();

  Future<void> _saveClass() async {
    if (!_formKey.currentState!.validate() ||
        _selectedTeacherId == null ||
        _selectedSemesterId == null) {
      return;
    }

    final newClass = ClassModel(
      id: widget.classId ??
          FirebaseFirestore.instance.collection('classes').doc().id,
      name: _nameController.text.trim(),
      semesterId: _selectedSemesterId!,
      semesterName: _selectedSemesterName ?? '',
      teacherId: _selectedTeacherId!,
      studentIds: const [],
      quizIds: const [],
    );

    await _classService.addClass(newClass);

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.classId == null ? "Add Class" : "Edit Class"),
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPaddingLarge),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Class name input
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "Class Name",
                  prefixIcon: Icon(Icons.class_),
                ),
                validator: (value) =>
                (value == null || value.isEmpty) ? "Enter class name" : null,
              ),
              const SizedBox(height: 16),

              // Teacher dropdown
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('teachers')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }
                  final teachers = snapshot.data!.docs
                      .map((doc) => Teacher.fromMap(
                      doc.data() as Map<String, dynamic>, doc.id))
                      .toList();

                  return DropdownButtonFormField<String>(
                    value: _selectedTeacherId,
                    decoration: const InputDecoration(
                      labelText: "Select Teacher",
                      prefixIcon: Icon(Icons.person),
                    ),
                    items: teachers.map((t) {
                      return DropdownMenuItem(
                        value: t.id,
                        child: Text(t.name),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedTeacherId = val),
                    validator: (val) =>
                    val == null ? "Please select a teacher" : null,
                  );
                },
              ),
              const SizedBox(height: 16),

              // Semester dropdown
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('semesters')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }
                  final semesters = snapshot.data!.docs
                      .map((doc) => Semester.fromMap(
                      doc.data() as Map<String, dynamic>, doc.id))
                      .toList();

                  return DropdownButtonFormField<String>(
                    value: _selectedSemesterId,
                    decoration: const InputDecoration(
                      labelText: "Select Semester",
                      prefixIcon: Icon(Icons.calendar_month),
                    ),
                    items: semesters.map((s) {
                      return DropdownMenuItem(
                        value: s.id,
                        child: Text(s.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      final semester =
                      semesters.firstWhere((s) => s.id == val);
                      setState(() {
                        _selectedSemesterId = semester.id;
                        _selectedSemesterName = semester.name;
                      });
                    },
                    validator: (val) =>
                    val == null ? "Please select a semester" : null,
                  );
                },
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _saveClass,
                child: const Text("Save Class"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
