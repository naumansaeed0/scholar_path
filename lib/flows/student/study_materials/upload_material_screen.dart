import 'dart:io';
import 'package:auto_route/auto_route.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/services/google_drive_service.dart';

@RoutePage()
class UploadMaterialScreen extends StatefulWidget {
  const UploadMaterialScreen({super.key});

  @override
  State<UploadMaterialScreen> createState() => _UploadMaterialScreenState();
}

class _UploadMaterialScreenState extends State<UploadMaterialScreen> {
  final _formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  File? pickedFile;
  String? fileType;
  bool _isUploading = false;

  final MaterialService materialService = MaterialService();
  final GoogleDriveService driveService = GoogleDriveService();

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'mp4', 'mov'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        pickedFile = File(result.files.single.path!);
        final ext = result.files.single.extension?.toLowerCase();
        if (ext == 'pdf') fileType = 'PDF';
        else if (ext == 'doc' || ext == 'docx') fileType = 'Word';
        else if (ext == 'mp4' || ext == 'mov') fileType = 'Video';
        else fileType = 'Other';
      });
    }
  }

  Future<void> _uploadFile() async {
    if (!_formKey.currentState!.validate() || pickedFile == null || fileType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Fill all fields and select a file.")),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You must be logged in to upload.")),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      // Upload file to Google Drive
      final driveFileId = await driveService.uploadFile(pickedFile!);

      if (driveFileId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ Upload to Drive failed.")),
        );
        return;
      }

      // Construct MaterialModel (private to student)
      final material = MaterialModel(
        id: '', // Firestore will generate
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        uploadedByUserId: user.uid,
        uploaderRole: 'student',
        ownerStudentId: user.uid,
        fileUrl: "https://drive.google.com/file/d/$driveFileId/view", // public link
        createdAt: DateTime.now(),
      );

      // Save material metadata in Firestore
      await materialService.addMaterial(material);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Upload successful!")),
      );
      context.router.pop();
      context.router.pop();
      context.router.push(const StudentMaterialListRoute());
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Upload Material"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _pickFile,
                icon: const Icon(Icons.attach_file),
                label: Text(pickedFile == null ? "Pick File" : "Change File"),
              ),
              if (pickedFile != null) ...[
                const SizedBox(height: 8),
                Text("Selected: ${pickedFile!.path.split('/').last}"),
              ],
              const SizedBox(height: 20),
              _isUploading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                onPressed: _uploadFile,
                child: const Text("Upload"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
