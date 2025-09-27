import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/student/study_materials/material_viewer_screen.dart';
import 'package:scholar_path/flows/student/widgets/material_card.dart';
import 'package:scholar_path/flows/student/view_models/dashboard_view_model.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/models/material_model.dart';

class StudyMaterialScreen extends StatefulWidget {
  const StudyMaterialScreen({super.key});

  @override
  State<StudyMaterialScreen> createState() => _StudyMaterialScreenState();
}

class _StudyMaterialScreenState extends State<StudyMaterialScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dashboardVM = Provider.of<DashboardViewModel>(context);
    final student = dashboardVM.currentStudent;

    if (student == null) {
      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Study Materials'),
          centerTitle: true,
          backgroundColor: AppColors.primary,
          bottom: TabBar(
            controller: _tabController,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: const [
              Tab(text: 'My Materials'),
              Tab(text: 'Class Shared'),
            ],
          ),
        ),
        body: const Center(child: Text('Loading your profile...')),
      );
    }

    // Only show materials that are published or in library
    final materials = dashboardVM.materials;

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
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Study Materials'),
          centerTitle: true,
          backgroundColor: AppColors.primary,
          bottom: TabBar(
            controller: _tabController,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: const [
              Tab(text: 'My Materials'),
              Tab(text: 'Class Shared'),
            ],
          ),
        ),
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

    final myMaterials = materials
        .where((m) => m.uploaderRole == 'student' && m.uploadedByUserId == student.id)
        .toList();
    final sharedMaterials = <MaterialModel>[];
    if (student.classIds.isNotEmpty) {
      // For now, use materials fetched in VM and filter by uploaderRole 'teacher' or 'admin' as shared
      sharedMaterials.addAll(
        materials.where((m) => m.uploaderRole == 'teacher' || m.uploaderRole == 'admin'),
      );
    }

    Widget buildMaterialList(List<MaterialModel> list) {
      if (list.isEmpty) {
        return Center(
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
                'No materials here yet.',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final material = list[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: AppConstants.itemSpacing),
            child: MaterialCard(
              title: material.title,
              type: material.uploaderRole,
              subtitle: material.description,
              icon: _getIconForType(material.title.split('.').last),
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
      );
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Study Materials'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'My Materials'),
            Tab(text: 'Class Shared'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          Stack(
            children: [
              buildMaterialList(myMaterials),
              Positioned(
                right: 16,
                bottom: 16,
                child: FloatingActionButton.extended(
                  onPressed: () {
                    // use AutoRoute generated route
                    context.router.push(const UploadMaterialRoute());
                  },
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Upload'),
                ),
              ),
              Positioned(
                left: 16,
                bottom: 16,
                child: FloatingActionButton.extended(
                  onPressed: () {
                    // TODO: implement generate quiz from my materials
                  },
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Generate Quiz'),
                ),
              ),
            ],
          ),
          buildMaterialList(sharedMaterials),
        ],
      ),
    );
  }
}
