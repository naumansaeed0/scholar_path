import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class FilePickerWidget extends StatelessWidget {
  final void Function(PlatformFile file) onFilePicked;

  const FilePickerWidget({super.key, required this.onFilePicked});

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result != null && result.files.isNotEmpty) {
      onFilePicked(result.files.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: _pickFile,
      icon: const Icon(Icons.upload_file),
      label: const Text('Upload File'),
    );
  }
}
