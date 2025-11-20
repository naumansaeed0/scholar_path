// lib/flows/admin/semester/add_semester_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/validators.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/widgets/common/custom_button.dart';
import 'package:scholar_path/widgets/common/custom_text_field.dart';
import 'package:uuid/uuid.dart';

@RoutePage()
class AddSemesterScreen extends StatefulWidget {
  const AddSemesterScreen({super.key});
  @override
  State<AddSemesterScreen> createState() => _AddSemesterScreenState();
}

class _AddSemesterScreenState extends State<AddSemesterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isLoading = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Select dates"), backgroundColor: Colors.red));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final semester = Semester(
          id: const Uuid().v4(),
          name: _nameController.text.trim(),
          startDate: _startDate!,
          endDate: _endDate!,
          classIds: []);
      await context.read<SemesterService>().addSemester(semester);
      if (mounted) context.router.pop();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime(2030)
    );
    if (picked != null) {
      setState(() => isStart ? _startDate = picked : _endDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final df = DateFormat.yMMMd();

    return Scaffold(
      appBar: AppBar(title: const Text('Add Semester')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.mediumSpacing),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomTextField(controller: _nameController, label: "Semester Name", icon: Icons.school, validator: Validators.validateName),
                  const SizedBox(height: 16),
                  ListTile(
                    title: Text(_startDate == null ? "Start Date" : df.format(_startDate!)),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () => _pickDate(true),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade300)),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    title: Text(_endDate == null ? "End Date" : df.format(_endDate!)),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () => _pickDate(false),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade300)),
                  ),
                  const SizedBox(height: 24),
                  CustomButton(text: "Save", onPressed: _save, isLoading: _isLoading),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}