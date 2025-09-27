import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/core/validators.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/auth_service.dart';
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
  
  final MaterialService _materialService = MaterialService();
  final ClassService _classService = ClassService();
  final AuthService _authService = AuthService();
  
  MaterialModel? _editingMaterial;
  List<ClassModel> _teacherClasses = [];
  ClassModel? _selectedClass;
  bool _isLoading = false;
  bool _loadingClasses = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      // Load teacher's classes
      final user = _authService.currentUser;
      if (user != null) {
        final classes = await _classService.getClassesByTeacher(user.uid);
        setState(() {
          _teacherClasses = classes;
          _loadingClasses = false;
        });
        
        // If classId is provided, select that class
        if (widget.classId != null) {
          _selectedClass = classes.firstWhere(
            (c) => c.id == widget.classId,
            orElse: () => classes.isNotEmpty ? classes.first : ClassModel(
              id: '',
              name: 'No Class',
              semesterId: '',
              teacherId: '',
              studentIds: [],
              quizIds: [],
              materialIds: [],
              createdAt: DateTime.now(),
              archived: false,
            ),
          );
        }
      }
      
      // Load material data if editing
      if (widget.materialId != null) {
        await _loadMaterialData();
      }
    } catch (e) {
      debugPrint("Error loading initial data: $e");
      setState(() => _loadingClasses = false);
    }
  }

  Future<void> _loadMaterialData() async {
    final material = await _materialService.getMaterial(widget.materialId!);
    if (material != null) {
      _editingMaterial = material;
      _titleController.text = material.title;
      _descriptionController.text = material.description;
      _fileUrlController.text = material.fileUrl ?? '';
      setState(() {});
    }
  }

  Future<void> _saveMaterial() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedClass == null && _teacherClasses.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a class"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = _authService.currentUser;
      if (user == null) {
        throw Exception("User not authenticated");
      }

      if (widget.materialId == null) {
        // Creating new material
        final newMaterial = MaterialModel(
          id: const Uuid().v4(),
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          fileUrl: _fileUrlController.text.trim().isEmpty 
              ? null 
              : _fileUrlController.text.trim(),
          createdAt: DateTime.now(),
          uploadedByUserId: user.uid,
          uploaderRole: 'teacher',
        );
        
        await _materialService.addMaterial(newMaterial);
        
        // Add material to selected class if class is selected
        if (_selectedClass != null) {
          final updatedClass = _selectedClass!.copyWith(
            materialIds: [..._selectedClass!.materialIds, newMaterial.id],
          );
          await _classService.updateClass(updatedClass);
        }
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Material added successfully"),
              backgroundColor: Colors.green,
            ),
          );
          context.router.pop();
          context.router.pop();
          context.router.push(const MaterialListRoute());
        }
      } else {
        // Updating existing material
        final updatedMaterial = _editingMaterial!.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          fileUrl: _fileUrlController.text.trim().isEmpty 
              ? null 
              : _fileUrlController.text.trim(),
        );
        
        await _materialService.updateMaterial(updatedMaterial);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Material updated successfully"),
              backgroundColor: Colors.green,
            ),
          );
          context.router.pop();
          context.router.pop();
          context.router.push(const MaterialListRoute());
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Material" : "Add Material"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _loadingClasses
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.screenPadding),
              child: Card(
                elevation: AppConstants.cardElevation,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.screenPadding),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Center(
                          child: Column(
                            children: [
                              Icon(
                                isEditing ? Icons.edit : Icons.add_box,
                                size: 60,
                                color: AppColors.primary.withOpacity(0.8),
                              ),
                              const SizedBox(height: AppConstants.mediumSpacing),
                              Text(
                                isEditing ? "Edit Material" : "Add New Material",
                                style: AppFonts.headlineMedium.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: AppConstants.smallSpacing),
                              Text(
                                isEditing 
                                    ? "Update material information"
                                    : "Create educational content for your students",
                                style: AppFonts.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppConstants.screenPaddingLarge),

                        // Class Selection (only show if not editing and classes available)
                        if (!isEditing && _teacherClasses.isNotEmpty) ...[
                          Text(
                            "Assign to Class",
                            style: AppFonts.titleLarge.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppConstants.mediumSpacing),
                          DropdownButtonFormField<ClassModel>(
                            value: _selectedClass,
                            decoration: const InputDecoration(
                              labelText: "Select Class",
                              prefixIcon: Icon(Icons.class_, color: AppColors.primary),
                              border: OutlineInputBorder(),
                            ),
                            items: _teacherClasses.map((classModel) {
                              return DropdownMenuItem(
                                value: classModel,
                                child: Text(classModel.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedClass = value;
                              });
                            },
                            validator: (value) => value == null ? "Please select a class" : null,
                          ),
                          const SizedBox(height: AppConstants.screenPaddingLarge),
                        ],

                        // Material Title
                        TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            labelText: "Material Title",
                            prefixIcon: Icon(Icons.title, color: AppColors.primary),
                            border: OutlineInputBorder(),
                            hintText: "Enter a descriptive title",
                          ),
                          validator: Validators.validateName,
                        ),
                        const SizedBox(height: AppConstants.itemSpacing),

                        // Description
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: "Description",
                            prefixIcon: Icon(Icons.description, color: AppColors.primary),
                            border: OutlineInputBorder(),
                            hintText: "Describe what this material covers",
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return "Description is required";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppConstants.itemSpacing),

                        // File URL
                        TextFormField(
                          controller: _fileUrlController,
                          decoration: const InputDecoration(
                            labelText: "File URL (Optional)",
                            prefixIcon: Icon(Icons.link, color: AppColors.primary),
                            border: OutlineInputBorder(),
                            hintText: "https://example.com/file.pdf",
                          ),
                        ),
                        const SizedBox(height: AppConstants.screenPaddingLarge),

                        // Save Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                              ),
                            ),
                            icon: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : Icon(
                                    isEditing ? Icons.save : Icons.add,
                                    color: Colors.white,
                                  ),
                            label: Text(
                              _isLoading 
                                  ? (isEditing ? "Updating..." : "Adding...")
                                  : (isEditing ? "Update Material" : "Add Material"),
                              style: AppFonts.bodyLarge.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: _isLoading ? null : _saveMaterial,
                          ),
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
