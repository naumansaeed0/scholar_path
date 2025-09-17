import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:scholar_path/repositories/file_repository.dart';
import 'package:scholar_path/models/user_file.dart';
import 'package:scholar_path/screens/study_materials/material_viewer_screen.dart';
import 'package:scholar_path/screens/study_materials/upload_material_screen.dart';
import 'widget/material_card.dart';

class StudyMaterialScreen extends StatefulWidget {
  const StudyMaterialScreen({super.key});

  @override
  State<StudyMaterialScreen> createState() => _StudyMaterialScreenState();
}

class _StudyMaterialScreenState extends State<StudyMaterialScreen> {
  final fileRepo = FileRepository();
  final user = FirebaseAuth.instance.currentUser;

  String filter = "All"; // All, PDF, Word
  bool _isRefreshing = false;

  IconData _getIconForType(String type) {
    switch (type) {
      case 'PDF':
        return Icons.picture_as_pdf_rounded;
      case 'Word':
        return Icons.description_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  Color _getColorForType(String type) {
    switch (type) {
      case 'PDF':
        return Colors.redAccent;
      case 'Word':
        return Colors.blueAccent;
      default:
        return Colors.grey;
    }
  }

  Future<void> _refreshFiles() async {
    setState(() => _isRefreshing = true);
    await Future.delayed(const Duration(milliseconds: 800)); // Simulated refresh
    setState(() => _isRefreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("You must be logged in to view files")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${user!.displayName ?? "My"} Materials',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshFiles,
        child: StreamBuilder<List<UserFile>>(
          stream: fileRepo.getUserFiles(user!.uid), // ✅ Only user’s files
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !_isRefreshing) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.folder_open,
                        size: 80,
                        color: theme.colorScheme.onSurface.withOpacity(0.5)),
                    const SizedBox(height: 12),
                    Text(
                      'No study materials uploaded yet.',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              );
            }

            var materials = snapshot.data!;
            if (filter != "All") {
              materials =
                  materials.where((f) => f.type == filter).toList();
            }

            if (materials.isEmpty) {
              return Center(
                child: Text(
                  "No $filter files found.",
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: materials.length,
              itemBuilder: (context, index) {
                final material = materials[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: MaterialCard(
                    title: material.name,
                    type: material.type,
                    icon: _getIconForType(material.type),
                    iconColor: _getColorForType(material.type), // ✅ colored icons
                    subtitle: material.description,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MaterialViewerScreen(file: material),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const UploadMaterialScreen()),
          );
        },
        icon: const Icon(Icons.cloud_upload_outlined),
        label: const Text('Upload New Material'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        elevation: 4.0,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
