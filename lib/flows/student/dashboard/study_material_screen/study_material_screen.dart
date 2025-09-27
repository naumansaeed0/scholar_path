import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/flows/student/study_materials/material_viewer_screen.dart';
import 'package:scholar_path/flows/student/widgets/material_card.dart';
import 'package:scholar_path/flows/student/view_models/dashboard_view_model.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';

class StudyMaterialScreen extends StatelessWidget {
  const StudyMaterialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dashboardVM = Provider.of<DashboardViewModel>(context);
    final student = dashboardVM.currentStudent;

    if (student == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Study Materials'),
          centerTitle: true,
          backgroundColor: AppColors.primary,
        ),
        body: const Center(child: Text('Loading your profile...')),
      );
    }

    // Only show materials that are published or in library
    final materials = dashboardVM.materials
        .where((m) => m.status == 'published' || m.isInLibrary)
        .toList();

    final theme = Theme.of(context);

    IconData _getIconForType(String type) {
      switch (type.toLowerCase()) {
        case 'pdf':
          return Icons.picture_as_pdf_rounded;
        case 'word':
          return Icons.description_rounded;
        default:
          return Icons.insert_drive_file_rounded;
      }
    }

    Color _getColorForType(String type) {
      switch (type.toLowerCase()) {
        case 'pdf':
          return Colors.redAccent;
        case 'word':
          return Colors.blueAccent;
        default:
          return Colors.grey;
      }
    }

    if (materials.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.folder_open,
                size: 80,
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
              const SizedBox(height: 12),
              Text(
                'No study materials uploaded yet.',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Materials'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        itemCount: materials.length,
        itemBuilder: (context, index) {
          final material = materials[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: AppConstants.itemSpacing),
            child: MaterialCard(
              title: material.title,
              type: material.uploaderRole, // or material.status if you prefer
              subtitle: material.description,
              icon: _getIconForType(material.title.split('.').last), // detect type from file extension
              iconColor: _getColorForType(material.title.split('.').last),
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
      ),
    );
  }
}
