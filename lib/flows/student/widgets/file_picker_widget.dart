// lib/flows/student/widgets/file_picker_widget.dart

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/flows/student/widgets/error_dialog.dart'; // Use refactored dialog

class FilePickerWidget extends StatelessWidget {
  final void Function(PlatformFile file) onFilePicked;
  final String buttonText;
  final List<String>? allowedExtensions; // Make extensions configurable

  const FilePickerWidget({
    super.key,
    required this.onFilePicked,
    this.buttonText = 'Select File', // Changed default text
    this.allowedExtensions, // e.g., ['pdf', 'doc', 'docx']
  });

  Future<void> _pickFile(BuildContext context) async {
    try {
      // Pick files with specified extensions or any if null
      final result = await FilePicker.platform.pickFiles(
        type: allowedExtensions != null ? FileType.custom : FileType.any,
        allowedExtensions: allowedExtensions,
      );

      if (result != null && result.files.isNotEmpty) {
        onFilePicked(result.files.first);
      }
    } catch (e) {
      // Use the refactored error dialog
      showErrorDialog(context, 'Failed to pick file: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); // Get theme

    return SizedBox(
      width: double.infinity, // Keep full width
      // Use height from button theme if defined, else fallback
      height: theme.elevatedButtonTheme.style?.minimumSize?.resolve({})?.height ?? AppConstants.buttonHeight,
      child: ElevatedButton.icon(
        onPressed: () => _pickFile(context),
        icon: const Icon(Icons.upload_file_outlined), // Use outline icon
        label: Text(buttonText),
        // Style comes directly from ElevatedButtonTheme in app_theme.dart
        style: theme.elevatedButtonTheme.style,
      ),
    );
  }
}