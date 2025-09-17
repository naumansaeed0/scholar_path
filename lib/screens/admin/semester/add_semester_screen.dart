import 'package:auto_route/auto_route.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:scholar_path/core/app_colors.dart';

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
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 180));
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
    super.dispose();
  }

  Future<void> _loadSemesterData() async {
    setState(() => _isLoading = true);
    final doc = await FirebaseFirestore.instance
        .collection('semesters')
        .doc(widget.semesterId)
        .get();
    if (doc.exists) {
      final data = doc.data()!;
      _nameController.text = (data['name'] ?? '') as String;
      _startDate = (data['startDate'] as Timestamp).toDate();
      _endDate = (data['endDate'] as Timestamp).toDate();
    }
    setState(() => _isLoading = false);
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != (isStart ? _startDate : _endDate)) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _saveSemester() async {
    if (!_formKey.currentState!.validate()) return;
    if (_endDate.isBefore(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End date cannot be before the start date.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final data = {
      'name': _nameController.text.trim(),
      'startDate': _startDate,
      'endDate': _endDate,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    final collection = FirebaseFirestore.instance.collection('semesters');
    if (widget.semesterId == null) {
      await collection.add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      await collection.doc(widget.semesterId).update(data);
    }
    setState(() => _isLoading = false);
    if (mounted) {
      context.router.pop();
    }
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
              Text(
                isEditing ? 'Modify semester details' : 'Fill in the new semester details',
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Semester Name',
                  hintText: 'e.g., Fall 2025',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                  prefixIcon: const Icon(Icons.school, color: AppColors.primary),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Semester name is required.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _buildDateSelectionTile(
                context,
                isStart: true,
                date: _startDate,
                label: 'Start Date',
              ),
              const SizedBox(height: 12),
              _buildDateSelectionTile(
                context,
                isStart: false,
                date: _endDate,
                label: 'End Date',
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
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
                    : Text(
                  isEditing ? 'Save Changes' : 'Add Semester',
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateSelectionTile(BuildContext context,
      {required bool isStart, required DateTime date, required String label}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        title: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.black87),
        ),
        subtitle: Text(
          DateFormat('EEEE, MMM d, y').format(date),
          style: const TextStyle(fontSize: 14, color: Colors.black54),
        ),
        trailing: const Icon(Icons.edit_calendar_outlined, color: AppColors.primary),
        onTap: () => _selectDate(context, isStart),
      ),
    );
  }
}