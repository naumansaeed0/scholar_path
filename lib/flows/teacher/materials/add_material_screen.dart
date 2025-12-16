// lib/flows/teacher/materials/add_material_screen.dart

import 'dart:io';
import 'package:auto_route/auto_route.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/validators.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/google_drive_service.dart'; // Import Drive Service
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/widgets/common/custom_button.dart';
import 'package:scholar_path/widgets/common/custom_text_field.dart';
import 'package:uuid/uuid.dart';

@RoutePage()
class AddMaterialScreen extends StatefulWidget {
  final String? materialId;
  final String? classId;

  const AddMaterialScreen({
    super.key,
    this.materialId,
    this.classId,
  });

  @override
  State<AddMaterialScreen> createState() => _AddMaterialScreenState();
}

class _AddMaterialScreenState extends State<AddMaterialScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  // File Picking State
  File? _pickedFile;
  String? _pickedFileName;

  MaterialModel? _editingMaterial;
  List<ClassModel> _teacherClasses = [];
  ClassModel? _selectedClass;
  bool _isLoadingData = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitialData());
  }

  Future<void> _loadInitialData() async {
    if (!mounted) return;
    setState(() => _isLoadingData = true);

    try {
      final authService = context.read<AuthService>();
      final classService = context.read<ClassService>();
      final materialService = context.read<MaterialService>();
      final user = authService.firebaseUser;

      if (user == null) throw Exception("Not authenticated");

      final results = await Future.wait([
        classService.getClassesByTeacher(user.uid),
        if (widget.materialId != null)
          materialService.getMaterialByIdFuture(widget.materialId!)
        else
          Future.value(null),
      ]);

      if (mounted) {
        setState(() {
          _teacherClasses = results[0] as List<ClassModel>;
          _editingMaterial = results[1] as MaterialModel?;

          // Handle Class Selection
          if (widget.classId != null) {
            try {
              _selectedClass = _teacherClasses.firstWhere((c) => c.id == widget.classId);
            } catch (_) {}
          } else if (_teacherClasses.isNotEmpty) {
            _selectedClass = _teacherClasses.first;
          }

          // Handle Editing State
          if (_editingMaterial != null) {
            _titleController.text = _editingMaterial!.title;
            _descriptionController.text = _editingMaterial!.description;
            if (_editingMaterial!.classId != null) {
              try {
                _selectedClass = _teacherClasses.firstWhere((c) => c.id == _editingMaterial!.classId);
              } catch (_) {}
            }
          }
          _isLoadingData = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingData = false);
    }
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'mp4', 'mov'],
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _pickedFile = File(result.files.single.path!);
          _pickedFileName = result.files.single.name;
        });
      }
    } catch (e) {
      _showFeedback("Error picking file: $e", isError: true);
    }
  }

  Future<void> _saveMaterial() async {
    if (!_formKey.currentState!.validate()) return;

    // Validation: Must pick a file if new, or have one if editing
    if (_pickedFile == null && _editingMaterial == null) {
      _showFeedback("Please select a file to upload.", isError: true);
      return;
    }

    setState(() => _isSaving = true);

    try {
      final materialService = context.read<MaterialService>();
      final classService = context.read<ClassService>();
      final driveService = context.read<GoogleDriveService>();
      final user = context.read<AuthService>().firebaseUser;

      if (user == null) throw Exception("User not authenticated");

      String? fileUrl;

      // 1. Upload File to Drive (if new file picked)
      if (_pickedFile != null) {
        fileUrl = await driveService.uploadFile(_pickedFile!);
        if (fileUrl == null) throw Exception("Failed to upload file to Drive.");
      } else {
        fileUrl = _editingMaterial?.fileUrl;
      }

      if (widget.materialId == null) {
        // --- Create New ---
        final newMaterial = MaterialModel(
          id: const Uuid().v4(),
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          fileUrl: fileUrl,
          createdAt: DateTime.now(),
          uploadedByUserId: user.uid,
          uploaderRole: 'teacher',
          classId: _selectedClass?.id,
          isApproved: true, // Teachers don't need approval
        );

        await materialService.addMaterial(newMaterial);

        // Link to Class
        if (_selectedClass != null) {
          final currentClass = await classService.getClassByIdFuture(_selectedClass!.id);
          if (currentClass != null) {
            final updatedClass = currentClass.copyWith(
              materialIds: [...currentClass.materialIds, newMaterial.id],
            );
            await classService.updateClass(updatedClass);
          }
        }
        _showFeedback("Material uploaded successfully!", isError: false);

      } else {
        // --- Update Existing ---
        final updatedMaterial = _editingMaterial!.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          fileUrl: fileUrl, // Updates URL if new file picked
          classId: _selectedClass?.id,
        );

        await materialService.updateMaterial(updatedMaterial);
        _showFeedback("Material updated successfully!", isError: false);
      }

      if (mounted) context.router.pop();

    } catch (e) {
      _showFeedback("Error: $e", isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showFeedback(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.materialId != null;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? "Edit Material" : "Upload Material")),
      body: _isLoadingData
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
                  if (_teacherClasses.isNotEmpty) ...[
                    DropdownButtonFormField<ClassModel?>(
                      value: _selectedClass,
                      decoration: const InputDecoration(
                        labelText: "Assign to Class",
                        prefixIcon: Icon(Icons.class_outlined),
                      ),
                      items: _teacherClasses.map((c) => DropdownMenuItem(value: c, child: Text(c.name))).toList(),
                      onChanged: (val) => setState(() => _selectedClass = val),
                    ),
                    const SizedBox(height: AppConstants.mediumSpacing),
                  ],

                  CustomTextField(
                    controller: _titleController,
                    label: "Title",
                    icon: Icons.title,
                    validator: Validators.validateField,
                  ),
                  const SizedBox(height: AppConstants.itemSpacing),
                  CustomTextField(
                    controller: _descriptionController,
                    label: "Description",
                    icon: Icons.description,
                    maxLines: 3,
                  ),
                  const SizedBox(height: AppConstants.largeSpacing),

                  // File Picker UI
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: theme.dividerColor),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.cloud_upload_outlined, size: 40, color: theme.colorScheme.primary),
                        const SizedBox(height: 8),
                        Text(_pickedFileName ?? (_editingMaterial?.fileUrl != null ? "File Attached (Tap to change)" : "No file selected"),
                            style: theme.textTheme.bodyMedium),
                        const SizedBox(height: 8),
                        CustomButton(
                          text: "Pick File",
                          onPressed: _pickFile,
                          isSecondary: true,
                          fullWidth: false,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppConstants.largeSpacing),
                  CustomButton(
                    text: isEditing ? "Update" : "Upload Material",
                    isLoading: _isSaving,
                    onPressed: _saveMaterial,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}