// lib/flows/student/materials/student_material_list_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/student/view_models/dashboard_view_model.dart';
import 'package:scholar_path/flows/student/widgets/material_card.dart';
import 'package:scholar_path/models/material_model.dart';

@RoutePage()
class StudentMaterialListScreen extends StatefulWidget {
  const StudentMaterialListScreen({super.key});

  @override
  State<StudentMaterialListScreen> createState() => _StudentMaterialListScreenState();
}

class _StudentMaterialListScreenState extends State<StudentMaterialListScreen>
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
    // Watch the VM for student data and materials list
    final dashboardVM = context.watch<DashboardViewModel>();
    final student = dashboardVM.currentStudent;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    // Student data is loaded by the parent DashboardScreen,
    // so we can safely assume student is not null here.
    // If it were null, the DashboardScreen would show a loading indicator.
    if (student == null) {
      return Scaffold(appBar: AppBar(title: const Text('Materials'))); // Should not be reached
    }

    // Filter the materials list from the ViewModel
    final materials = dashboardVM.materials;
    final myMaterials = materials
        .where((m) => m.ownerStudentId == student.id)
        .toList();
    final sharedMaterials = materials
        .where((m) => m.ownerStudentId != student.id) // Simple filter for shared
        .toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // No back button
        title: const Text('Study Materials'),
        centerTitle: true,
        // AppBar style from theme
        bottom: TabBar(
          controller: _tabController,
          // TabBar style from theme
          tabs: const [
            Tab(text: 'My Materials'),
            Tab(text: 'Class Shared'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // "My Materials" Tab
          Stack(
            children: [
              _buildMaterialList(myMaterials, theme),
              Positioned(
                right: 16,
                bottom: 16,
                child: FloatingActionButton( // Standard FAB
                  onPressed: () {
                    // Navigate to the Upload screen
                    context.router.push(const UploadMaterialRoute());
                  },
                  tooltip: 'Upload Material',
                  // Style from theme
                  child: const Icon(Icons.upload_file_outlined),
                ),
              ),
              Positioned(
                left: 16,
                bottom: 16,
                child: FloatingActionButton.extended( // Extended FAB for AI
                  onPressed: () {
                    // TODO: Implement AI quiz generation from "My Materials" list
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('AI Quiz Generation coming soon!')),
                    );
                  },
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: const Text('Generate Quiz'),
                  // Use secondary/tertiary colors from theme
                  backgroundColor: theme.colorScheme.secondaryContainer,
                  foregroundColor: theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ],
          ),
          // "Class Shared" Tab
          _buildMaterialList(sharedMaterials, theme),
        ],
      ),
    );
  }

  /// Builds the list view for materials or an empty state message.
  Widget _buildMaterialList(List<MaterialModel> list, ThemeData theme) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.folder_off_outlined, // Use outline icon
              size: 80,
              color: theme.colorScheme.onSurface.withOpacity(0.4),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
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
      // Use consistent padding
      padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final material = list[index];
        // Use the refactored MaterialCard
        return MaterialCard(
          title: material.title,
          subtitle: material.description,
          // Pass fileUrl so card can determine icon
          type: material.fileUrl?.split('.').last.toUpperCase(),
          onTap: () {
            // Navigate using AutoRoute
            context.router.push(MaterialViewerRoute(file: material));
          },
        );
      },
    );
  }
}