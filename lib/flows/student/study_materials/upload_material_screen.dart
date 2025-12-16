// lib/flows/student/materials/upload_material_screen.dart

import 'dart:io';
import 'package:auto_route/auto_route.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/validators.dart';
import 'package:scholar_path/flows/student/view_models/dashboard_view_model.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/services/auth_service.dart';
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
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'mp4', 'mov'],
      );
      if (result != null && result.files.single.path != null) {
        setState(() {
          _pickedFile = File(result.files.single.path!);
          _fileName = result.files.single.name;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error picking file: $e")));
    }
  }

  Future<void> _uploadFile() async {
    if (!_formKey.currentState!.validate()) return;
    if (_pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select a file.")));
      return;
    }

    final authService = context.read<AuthService>();
    final driveService = context.read<GoogleDriveService>();
    final materialService = context.read<MaterialService>();
    final dashboardVM = context.read<DashboardViewModel>();
    final user = authService.firebaseUser;

    if (user == null) return;

    setState(() => _isUploading = true);

    try {
      // 1. Upload to Drive
      final driveFileUrl = await driveService.uploadFile(_pickedFile!);
      if (driveFileUrl == null) throw Exception("Upload failed");

      // 2. Save to DB
      final material = MaterialModel(
        id: const Uuid().v4(),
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

      // 3. Refresh Dashboard
      await dashboardVM.loadCurrentStudent(user.uid, forceRefresh: true);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Uploaded successfully!")));
        context.router.pop();
      }

    } catch (e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Upload failed: $e")));
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text("Upload New Material")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.mediumSpacing),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomTextField(controller: _titleController, label: 'Title', icon: Icons.title, validator: Validators.validateField),
                  const SizedBox(height: 16),
                  CustomTextField(controller: _descriptionController, label: 'Description', icon: Icons.description, maxLines: 3),
                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(border: Border.all(color: theme.dividerColor), borderRadius: BorderRadius.circular(8)),
                    child: Column(
                      children: [
                        Icon(Icons.upload_file, size: 40, color: theme.colorScheme.primary),
                        const SizedBox(height: 8),
                        Text(_fileName ?? "No file selected"),
                        const SizedBox(height: 8),
                        CustomButton(text: "Select File", onPressed: _pickFile, isSecondary: true, fullWidth: false),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  CustomButton(
                    text: "Upload Material",
                    isLoading: _isUploading,
                    onPressed: _uploadFile,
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