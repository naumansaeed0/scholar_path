// lib/flows/student/materials/student_material_list_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart';
import 'package:scholar_path/flows/student/view_models/dashboard_view_model.dart';
import 'package:scholar_path/flows/student/widgets/material_card.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/generate_quiz_service.dart';

@RoutePage()
class StudentMaterialListScreen extends StatefulWidget {
  const StudentMaterialListScreen({super.key});

  @override
  State<StudentMaterialListScreen> createState() => _StudentMaterialListScreenState();
}

class _StudentMaterialListScreenState extends State<StudentMaterialListScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String? _generatingMaterialId; // Tracks which card is loading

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

  Future<void> _handleGenerateQuiz(MaterialModel material) async {
    if (_generatingMaterialId != null) return; // Prevent double click

    final user = context.read<AuthService>().firebaseUser;
    if (user == null) return;

    if (material.fileUrl == null || material.fileUrl!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error: No file link found.")));
      return;
    }

    setState(() => _generatingMaterialId = material.id);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Generating quiz...")));

    try {
      final genQuizService = context.read<GenerateQuizService>();
      final dashboardVM = context.read<DashboardViewModel>();

      // 1. Generate
      await genQuizService.generateQuiz(
        materialId: material.id,
        uploaderId: user.uid,
      );

      // 2. Force Refresh Dashboard (so the new quiz shows up in the Quiz Tab)
      await dashboardVM.loadCurrentStudent(user.uid, forceRefresh: true);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text("✅ Quiz generated! Go to Quizzes tab to start."),
              action: SnackBarAction(
                label: "VIEW",
                onPressed: () => AutoTabsRouter.of(context).setActiveIndex(2), // Jump to Quiz Tab
              ),
            )
        );
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Generation failed: $e"), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _generatingMaterialId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboardVM = context.watch<DashboardViewModel>();
    final student = dashboardVM.currentStudent;
    final theme = Theme.of(context);

    if (student == null) {
      return const Scaffold(body: Center(child: Text('Loading...')));
    }

    final materials = dashboardVM.materials;
    final myMaterials = materials.where((m) => m.ownerStudentId == student.id).toList();
    final sharedMaterials = materials.where((m) => m.classId != null).toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Study Materials'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'My Uploads'),
            Tab(text: 'Class Materials'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // My Materials Tab (Can Generate Quiz)
          Stack(
            children: [
              _buildMaterialList(myMaterials, theme, canGenerateQuiz: true),
              Positioned(
                right: 16,
                bottom: 16,
                child: FloatingActionButton(
                  onPressed: () => context.router.push(const UploadMaterialRoute()),
                  tooltip: 'Upload Material',
                  child: const Icon(Icons.upload_file_outlined),
                ),
              ),
            ],
          ),
          // Class Materials Tab (View Only)
          _buildMaterialList(sharedMaterials, theme, canGenerateQuiz: false),
        ],
      ),
    );
  }

  Widget _buildMaterialList(List<MaterialModel> list, ThemeData theme, {required bool canGenerateQuiz}) {
    if (list.isEmpty) {
      return const EmptyStateWidget(
        message: "No materials found.",
        icon: Icons.folder_off_outlined,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final material = list[index];
        final isGenerating = _generatingMaterialId == material.id;

        return MaterialCard(
          title: material.title,
          subtitle: material.description,
          type: material.fileUrl?.split('.').last.toUpperCase(),
          onTap: () {
            context.router.push(MaterialViewerRoute(file: material));
          },
          // --- LOGIC CHANGE: Only show button if allowed ---
          trailing: canGenerateQuiz
              ? (isGenerating
              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
              : IconButton(
            icon: const Icon(Icons.auto_awesome_outlined),
            tooltip: "Generate Quiz",
            color: theme.colorScheme.primary,
            onPressed: () => _handleGenerateQuiz(material),
          ))
              : null, // No trailing widget for class materials
          // ------------------------------------------------
        );
      },
    );
  }
}