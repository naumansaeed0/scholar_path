// lib/flows/teacher/materials/add_material_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/validators.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/widgets/common/custom_button.dart';
import 'package:scholar_path/widgets/common/custom_text_field.dart';
import 'package:uuid/uuid.dart';

@RoutePage()
class AddMaterialScreen extends StatefulWidget {
  final String? materialId;
  final String? classId; // Optional class association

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
  final _fileUrlController = TextEditingController();

  MaterialModel? _editingMaterial;
  List<ClassModel> _teacherClasses = [];
  ClassModel? _selectedClass; // This is nullable
  bool _isLoadingData = true;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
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

      final classes = results[0] as List<ClassModel>;
      final material = results[1] as MaterialModel?;

      if (mounted) {
        setState(() {
          _teacherClasses = classes;

          // --- FIX: Safely find the class ---
          ClassModel? foundClass;
          if (widget.classId != null && classes.isNotEmpty) {
            try {
              foundClass = classes.firstWhere((c) => c.id == widget.classId);
            } catch (e) {
              foundClass = null; // Not found
            }
          }
          _selectedClass = foundClass;
          // ---------------------------------

          if (material != null) {
            _editingMaterial = material;
            _titleController.text = material.title;
            _descriptionController.text = material.description;
            _fileUrlController.text = material.fileUrl ?? '';

            // --- FIX: Safely find the class for the material ---
            if (material.classId != null && classes.isNotEmpty) {
              try {
                _selectedClass = classes.firstWhere((c) => c.id == material.classId);
              } catch (e) {
                _selectedClass = null; // Not found
              }
            }
            // ---------------------------------
          }
          _isLoadingData = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingData = false;
          _error = "Error loading data: $e";
        });
      }
    }
  }


  Future<void> _saveMaterial() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedClass == null && _teacherClasses.isNotEmpty) {
      _showFeedback("Please select a class", isError: true);
      return;
    }

    setState(() => _isSaving = true);

    try {
      final materialService = context.read<MaterialService>();
      final classService = context.read<ClassService>();
      final authService = context.read<AuthService>();
      final user = authService.firebaseUser;

      if (user == null) throw Exception("User not authenticated");

      if (widget.materialId == null) {
        // Create New
        final newMaterial = MaterialModel(
          id: const Uuid().v4(),
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          fileUrl: _fileUrlController.text.trim().isEmpty ? null : _fileUrlController.text.trim(),
          createdAt: DateTime.now(),
          uploadedByUserId: user.uid,
          uploaderRole: 'teacher',
          classId: _selectedClass?.id,
        );

        await materialService.addMaterial(newMaterial);

        if (_selectedClass != null) {
          final updatedClass = _selectedClass!.copyWith(
            materialIds: [..._selectedClass!.materialIds, newMaterial.id],
          );
          await classService.updateClass(updatedClass);
        }

        _showFeedback("Material added successfully", isError: false);

      } else {
        // Update Existing
        final updatedMaterial = _editingMaterial!.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          fileUrl: _fileUrlController.text.trim().isEmpty ? null : _fileUrlController.text.trim(),
          classId: _selectedClass?.id,
        );

        await materialService.updateMaterial(updatedMaterial);

        // TODO: Add logic to update class linkages if class was changed

        _showFeedback("Material updated successfully", isError: false);
      }

      if (mounted) {
        context.router.pop();
      }

    } catch (e) {
      _showFeedback("Error: ${e.toString()}", isError: true);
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
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _fileUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.materialId != null;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Material" : "Add Material"),
      ),
      body: _isLoadingData
          ? const LoadingIndicator()
          : _error != null
          ? Center(child: Text(_error!))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Card(
          elevation: theme.cardTheme.elevation,
          shape: theme.cardTheme.shape,
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.mediumSpacing),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Center(
                    child: Icon(
                      isEditing ? Icons.edit_document : Icons.add_to_drive_outlined,
                      size: 60,
                      color: theme.colorScheme.primary.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  Center(
                    child: Text(
                      isEditing ? "Edit Material" : "Add New Material",
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.smallSpacing),
                  Center(
                    child: Text(
                      isEditing
                          ? "Update material information"
                          : "Create educational content for your students",
                      style: textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppConstants.largeSpacing),

                  // Class Selection
                  if (_teacherClasses.isNotEmpty) ...[
                    DropdownButtonFormField<ClassModel?>(
                      value: _selectedClass, // value is nullable
                      decoration: const InputDecoration(
                        labelText: "Assign to Class",
                        prefixIcon: Icon(Icons.class_outlined),
                      ),
                      items: _teacherClasses.map((classModel) {
                        return DropdownMenuItem<ClassModel>( // items are non-null
                          value: classModel,
                          child: Text(classModel.name),
                        );
                      }).toList(),
                      onChanged: (ClassModel? value) { // onChanged accepts nullable
                        setState(() {
                          _selectedClass = value;
                        });
                      },
                      validator: (value) => value == null ? "Please select a class" : null,
                    ),
                    const SizedBox(height: AppConstants.mediumSpacing),
                  ],

                  // Material Title
                  CustomTextField(
                    controller: _titleController,
                    label: "Material Title",
                    icon: Icons.title,
                    validator: Validators.validateField,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppConstants.itemSpacing),

                  // Description
                  CustomTextField(
                    controller: _descriptionController,
                    label: "Description",
                    icon: Icons.description_outlined,
                    maxLines: 4,
                    validator: (value) => Validators.validateField(value, fieldName: "Description"),
                    textInputAction: TextInputAction.newline,
                  ),
                  const SizedBox(height: AppConstants.itemSpacing),

                  // File URL
                  CustomTextField(
                    controller: _fileUrlController,
                    label: "File URL (PDF, Video, etc.)",
                    icon: Icons.link,
                    validator: Validators.validateUrl,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: AppConstants.largeSpacing),

                  // Save Button
                  CustomButton(
                    text: isEditing ? "Update Material" : "Add Material",
                    isLoading: _isSaving,
                    onPressed: _saveMaterial,
                    leadingIcon: isEditing ? Icons.save_outlined : Icons.add,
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