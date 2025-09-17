import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/services/material_service.dart';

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

  final MaterialService _materialService = MaterialService();
  MaterialModel? _editingMaterial;

  @override
  void initState() {
    super.initState();
    if (widget.materialId != null) {
      _loadMaterialData();
    }
  }

  Future<void> _loadMaterialData() async {
    final material = await _materialService.getMaterial(widget.materialId!);
    if (material != null) {
      _editingMaterial = material;
      _titleController.text = material.title;
      _descriptionController.text = material.description;
      setState(() {});
    }
  }

  Future<void> _saveMaterial() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      if (widget.materialId == null) {
        final newMaterial = MaterialModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          createdAt: DateTime.now(),
          uploadedByUserId: "teacherId_placeholder", // TODO: replace with logged-in teacher ID
          fileUrl: "", uploaderRole: '', // TODO: handle file upload
        );
        await _materialService.addMaterial(newMaterial);
      } else {
        await _materialService.updateMaterial(widget.materialId!, {
          "title": _titleController.text.trim(),
          "description": _descriptionController.text.trim(),
        });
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
