import 'package:auto_route/auto_route.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/services/semester_service.dart';

@RoutePage()
class AddSemesterScreen extends StatefulWidget {
  final String? semesterId;

  const AddSemesterScreen({super.key, @PathParam('semesterId') this.semesterId});

  @override
  State<AddSemesterScreen> createState() => _AddSemesterScreenState();
}

class _AddSemesterScreenState extends State<AddSemesterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _startController = TextEditingController();
  final _endController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.semesterId != null) {
      _loadSemesterData();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  Future<void> _loadSemesterData() async {
    setState(() => _isLoading = true);
    final semester = await SemesterService().getSemester(widget.semesterId!);
    if (semester != null) {
      _nameController.text = semester.name;
      _startController.text = semester.startDate;
      _endController.text = semester.endDate;
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveSemester() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final semester = Semester(
      id: widget.semesterId ?? FirebaseFirestore.instance.collection('semesters').doc().id,
      name: _nameController.text.trim(),
      startDate: _startController.text.trim(),
      endDate: _endController.text.trim(),
    );

    if (widget.semesterId == null) {
      await SemesterService().addSemester(semester);
    } else {
      await SemesterService().updateSemester(semester.id, semester.toMap());
    }

    setState(() => _isLoading = false);
    if (mounted) context.router.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.semesterId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Semester' : 'Add Semester',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        elevation: 4.0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Semester Name',
                  hintText: 'e.g., Fall 2025',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.school, color: AppColors.primary),
                ),
                validator: (value) =>
                value == null || value.isEmpty ? 'Semester name is required' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _startController,
                decoration: const InputDecoration(
                  labelText: 'Start Date',
                  hintText: 'YYYY-MM-DD',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.date_range, color: AppColors.primary),
                ),
                validator: (value) =>
                value == null || value.isEmpty ? 'Start date is required' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _endController,
                decoration: const InputDecoration(
                  labelText: 'End Date',
                  hintText: 'YYYY-MM-DD',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.event, color: AppColors.primary),
                ),
                validator: (value) =>
                value == null || value.isEmpty ? 'End date is required' : null,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveSemester,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
                child: _isLoading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                )
                    : Text(
                  isEditing ? 'Save Changes' : 'Add Semester',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
