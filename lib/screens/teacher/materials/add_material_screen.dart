import 'package:auto_route/auto_route.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';

@RoutePage()
class AddMaterialScreen extends StatefulWidget {
  final String? materialId;

  const AddMaterialScreen({super.key, this.materialId});

  @override
  State<AddMaterialScreen> createState() => _AddMaterialScreenState();
}

class _AddMaterialScreenState extends State<AddMaterialScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isLoading = false;
  bool _allowStudents = false;

  @override
  void initState() {
    super.initState();
    if (widget.materialId != null) {
      _loadMaterialData();
    }
  }

  Future<void> _loadMaterialData() async {
    final doc = await FirebaseFirestore.instance
        .collection('materials')
        .doc(widget.materialId)
        .get();

    final data = doc.data();
    if (data != null) {
      _titleController.text = data['title'] ?? '';
      _descriptionController.text = data['description'] ?? '';
      _allowStudents = data['allowStudents'] ?? false;
      setState(() {});
    }
  }

  Future<void> _saveMaterial() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final materialData = {
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'allowStudents': _allowStudents,
      'createdAt': FieldValue.serverTimestamp(),
    };

    try {
      if (widget.materialId == null) {
        await FirebaseFirestore.instance
            .collection('materials')
            .add(materialData);
      } else {
        await FirebaseFirestore.instance
            .collection('materials')
            .doc(widget.materialId)
            .update(materialData);
      }
      if (mounted) context.router.pop();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.materialId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Material" : "Add Material"),
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: "Title",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                v == null || v.isEmpty ? "Title is required" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: "Description",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                value: _allowStudents,
                onChanged: (val) {
                  setState(() {
                    _allowStudents = val;
                  });
                },
                title: const Text("Allow students to view this material"),
                activeColor: AppColors.primary,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveMaterial,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                    isEditing ? "Update Material" : "Add Material",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
