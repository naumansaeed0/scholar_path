import 'package:auto_route/auto_route.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';

@RoutePage()
class AddTeacherScreen extends StatefulWidget {
  final String? teacherId;

  const AddTeacherScreen({super.key, @PathParam('teacherId') this.teacherId});

  @override
  State<AddTeacherScreen> createState() => _AddTeacherScreenState();
}

class _AddTeacherScreenState extends State<AddTeacherScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _specializationController = TextEditingController();
  String? _selectedClassId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.teacherId != null) {
      _loadTeacherData();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _specializationController.dispose();
    super.dispose();
  }

  Future<void> _loadTeacherData() async {
    setState(() => _isLoading = true);
    final doc = await FirebaseFirestore.instance
        .collection('teachers')
        .doc(widget.teacherId)
        .get();
    if (doc.exists) {
      final data = doc.data()!;
      _nameController.text = (data['name'] ?? '') as String;
      _emailController.text = (data['email'] ?? '') as String;
      _specializationController.text = (data['specialization'] ?? '') as String;
      _selectedClassId = data['assignedClassId'] as String?;
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveTeacher() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final data = {
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'specialization': _specializationController.text.trim(),
      'assignedClassId': _selectedClassId,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    final collection = FirebaseFirestore.instance.collection('teachers');
    if (widget.teacherId == null) {
      await collection.add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      await collection.doc(widget.teacherId).update(data);
    }
    setState(() => _isLoading = false);
    if (mounted) {
      context.router.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.teacherId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Teacher' : 'Add Teacher',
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
                isEditing ? 'Modify teacher details' : 'Fill in the new teacher details',
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: _inputDecoration(
                    'Teacher Name', 'e.g., Jane Doe', Icons.person_rounded),
                validator: (value) => value == null || value.isEmpty ? 'Teacher name is required.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: _inputDecoration(
                    'Email', 'e.g., jane.doe@example.com', Icons.email_rounded),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Email is required.';
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) return 'Enter a valid email address.';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _specializationController,
                decoration: _inputDecoration(
                    'Specialization', 'e.g., Computer Science', Icons.psychology_rounded),
              ),
              const SizedBox(height: 20),
              const Text(
                'Assign Class',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87),
              ),
              const SizedBox(height: 8),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('classes').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                  }
                  if (snapshot.hasError) {
                    return const Text('Error loading classes.', style: TextStyle(color: Colors.red));
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Text('No classes found.', style: TextStyle(color: Colors.black54));
                  }

                  final classes = snapshot.data!.docs;
                  return DropdownButtonFormField<String>(
                    value: _selectedClassId,
                    decoration: _inputDecoration(
                        'Select Class', null, Icons.school_rounded,
                        isDropdown: true),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('No Class'),
                      ),
                      ...classes.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return DropdownMenuItem(
                          value: doc.id,
                          child: Text(data['name'] ?? 'Unnamed'),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedClassId = value;
                      });
                    },
                  );
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveTeacher,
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
                  isEditing ? 'Save Changes' : 'Add Teacher',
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

  InputDecoration _inputDecoration(String labelText, String? hintText, IconData icon,
      {bool isDropdown = false}) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      filled: true,
      fillColor: isDropdown ? Colors.white : Colors.grey[100],
      prefixIcon: Icon(icon, color: AppColors.primary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }
}