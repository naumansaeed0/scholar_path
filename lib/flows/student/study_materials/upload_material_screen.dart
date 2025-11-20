// lib/flows/student/materials/upload_material_screen.dart

import 'dart:io';
import 'package:auto_route/auto_route.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/core/validators.dart';
import 'package:scholar_path/flows/student/view_models/dashboard_view_model.dart';
import 'package:scholar_path/flows/student/widgets/error_dialog.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/generate_quiz_service.dart';
import 'package:scholar_path/services/google_drive_service.dart';
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/widgets/common/custom_button.dart';
import 'package:scholar_path/widgets/common/custom_text_field.dart';
import 'package:uuid/uuid.dart';

@RoutePage()
class UploadMaterialScreen extends StatefulWidget {
  const UploadMaterialScreen({super.key});

  @override
  State<UploadMaterialScreen> createState() => _UploadMaterialScreenState();
}

class _UploadMaterialScreenState extends State<UploadMaterialScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  File? _pickedFile;
  String? _fileName;
  bool _isUploading = false;

  Future<void> _pickFile() async {
    const allowedExtensions = ['pdf', 'doc', 'docx', 'mp4', 'mov'];

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _pickedFile = File(result.files.single.path!);
          _fileName = result.files.single.name;
        });
      }
    } catch (e) {
      _showFeedbackSnackBar('File picking failed: $e', isError: true);
    }
  }

  Future<void> _uploadFile() async {
    if (!_formKey.currentState!.validate()) return;
    if (_pickedFile == null) {
      _showFeedbackSnackBar("Please select a file to upload.", isError: true);
      return;
    }

    final authService = context.read<AuthService>();
    final driveService = context.read<GoogleDriveService>();
    final materialService = context.read<MaterialService>();
    final genQuizService = context.read<GenerateQuizService>();
    final dashboardVM = context.read<DashboardViewModel>();
    final user = authService.firebaseUser;

    if (user == null) {
      _showFeedbackSnackBar("You must be logged in to upload.", isError: true);
      return;
    }

    setState(() => _isUploading = true);

    try {
      final driveFileUrl = await driveService.uploadFile(_pickedFile!);
      if (driveFileUrl == null) throw Exception("Upload to Google Drive failed.");

      final materialId = const Uuid().v4();
      final material = MaterialModel(
        id: materialId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        uploadedByUserId: user.uid,
        uploaderRole: 'student',
        ownerStudentId: user.uid,
        fileUrl: driveFileUrl,
        createdAt: DateTime.now(),
        isApproved: true,
      );
      await materialService.addMaterial(material);

      try {
        await genQuizService.generateQuiz(
          materialId: materialId,
          uploaderId: user.uid,
        );
        _showFeedbackSnackBar("Upload & AI Quiz Generation successful!", isError: false);
      } catch (e) {
        _showFeedbackSnackBar("Upload successful, but AI Quiz Generation failed: $e", isError: true);
      }

      await dashboardVM.loadCurrentStudent(user.uid);
      if (mounted) context.router.pop();

    } catch (e) {
      if (mounted) showErrorDialog(context, "Upload Failed: ${e.toString()}");
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _showFeedbackSnackBar(String message, {required bool isError}) {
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Upload New Material"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                controller: _titleController,
                label: 'Title',
                icon: Icons.title,
                validator: Validators.validateField,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppConstants.mediumSpacing),
              CustomTextField(
                controller: _descriptionController,
                label: 'Description',
                icon: Icons.description_outlined,
                validator: Validators.validateField,
                maxLines: 4,
                textInputAction: TextInputAction.newline,
              ),
              const SizedBox(height: AppConstants.largeSpacing),

              CustomButton(
                text: _pickedFile == null ? 'Select File' : 'Change File',
                onPressed: _pickFile,
                isSecondary: true,
                leadingIcon: Icons.attach_file_outlined,
              ),
              if (_fileName != null) ...[
                const SizedBox(height: AppConstants.itemSpacing),
                Center(
                  child: Text(
                    "Selected: $_fileName",
                    style: textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              const SizedBox(height: AppConstants.largeSpacing * 1.5),

              if (_isUploading)
              // --- FIX: Removed 'message' parameter ---
                const LoadingIndicator(),
              if (!_isUploading)
                CustomButton(
                  text: 'Upload & Generate Quiz (AI)',
                  onPressed: _uploadFile,
                  leadingIcon: Icons.cloud_upload_outlined,
                ),

              const SizedBox(height: AppConstants.mediumSpacing),
              Text(
                "Note: Quiz generation requires a working FastAPI server.",
                style: textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant.withOpacity(0.7)),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}