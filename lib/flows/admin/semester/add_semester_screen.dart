// flows/admin/semester/add_semester_screen.dart
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:uuid/uuid.dart';

@RoutePage()
class AddSemesterScreen extends StatefulWidget {
  const AddSemesterScreen({super.key});
  @override
  State<AddSemesterScreen> createState() => _AddSemesterScreenState();
}

class _AddSemesterScreenState extends State<AddSemesterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameC = TextEditingController();
  DateTime? _start;
  DateTime? _end;
  final SemesterService _semService = SemesterService();

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false) || _start == null || _end == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Fill fields')));
      return;
    }
    final sem = Semester(
        id: const Uuid().v4(),
        name: _nameC.text.trim(),
        startDate: _start!,
        endDate: _end!,
        classIds: []);
    await _semService.addSemester(sem);
    if (mounted) context.router.pop();
    if (mounted) context.router.pop();
    if (mounted) context.router.push(const SemesterListRoute());
  }

  Future<void> _pickStart() async {
    final d = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime(2100));
    if (d != null) setState(() => _start = d);
  }

  Future<void> _pickEnd() async {
    final d = await showDatePicker(
        context: context,
        initialDate: _start ?? DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime(2100));
    if (d != null) setState(() => _end = d);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Add Semester'),
          backgroundColor: AppColors.primary),
      body: Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 8,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form( // <-- ADD THE FORM WIDGET HERE
                key: _formKey, // <-- ASSIGN THE KEY HERE
                child: Column(
                  children: [
                    TextFormField(
                        controller: _nameC,
                        decoration:
                        const InputDecoration(labelText: 'Semester name'),
                        // Add a validator to make the form validation useful
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a name.';
                          }
                          return null; // Null means validation passed
                        }),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                          child: ElevatedButton(
                              onPressed: _pickStart,
                              child: Text(_start == null
                                  ? 'Pick start date'
                                  : _start!
                                  .toLocal()
                                  .toString()
                                  .split(' ')
                                  .first))),
                      const SizedBox(width: 8),
                      Expanded(
                          child: ElevatedButton(
                              onPressed: _pickEnd,
                              child: Text(_end == null
                                  ? 'Pick end date'
                                  : _end!.toLocal().toString().split(' ').first)))
                    ]),
                    const SizedBox(height: 18),
                    SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                            onPressed: _save,
                            child: const Text('Save Semester'))),
                  ],
                ),
              ), // <-- CLOSING FORM WIDGET
            ),
          )),
    );
  }
}
