// lib/flows/teacher/materials/material_list_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/flows/student/widgets/material_card.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/generate_quiz_service.dart';
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class MaterialListScreen extends StatefulWidget {
  const MaterialListScreen({super.key});

  @override
  State<MaterialListScreen> createState() => _MaterialListScreenState();
}

class _MaterialListScreenState extends State<MaterialListScreen> {
  String? _generatingMaterialId;

  Future<void> _handleGenerateQuiz(MaterialModel material) async {
    if (_generatingMaterialId != null) return;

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
      final classService = context.read<ClassService>();

      // 1. Generate Quiz via API
      final newQuizId = await genQuizService.generateQuiz(
        materialId: material.id,
        uploaderId: user.uid,
      );

      // 2. Link to Class (The Important Logic Fix)
      if (material.classId != null) {
        final currentClass = await classService.getClassByIdFuture(material.classId!);
        if (currentClass != null) {
          final updatedClass = currentClass.copyWith(
              quizIds: [...currentClass.quizIds, newQuizId]
          );
          await classService.updateClass(updatedClass);
          print("🔗 Linked quiz $newQuizId to class ${currentClass.name}");
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ Quiz generated! Check your Quizzes.")));

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Generation failed: $e"), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _generatingMaterialId = null);
    }
  }

  Future<void> _deleteMaterial(MaterialModel material) async {
    final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
            title: const Text('Delete Material?'),
            actions: [
              TextButton(onPressed: ()=>Navigator.pop(ctx, false), child: const Text('Cancel')),
              ElevatedButton(onPressed: ()=>Navigator.pop(ctx, true), child: const Text('Delete')),
            ]
        )
    );

    if (confirm == true) {
      await context.read<MaterialService>().deleteMaterial(material.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final materialService = context.read<MaterialService>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Materials"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () {
              context.router.push(AddMaterialRoute());
            },
          ),
        ],
      ),
      drawer: const CommonDrawer(),
      body: StreamBuilder<List<MaterialModel>>(
        stream: materialService.getAllMaterialsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator();
          }
          final materials = snapshot.data ?? [];

          if (materials.isEmpty) {
            return const EmptyStateWidget(message: "No materials found.", icon: Icons.menu_book_outlined);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
            itemCount: materials.length,
            itemBuilder: (context, index) {
              final material = materials[index];
              final isGenerating = _generatingMaterialId == material.id;

              return MaterialCard(
                title: material.title,
                subtitle: material.description,
                type: material.fileUrl?.split('.').last.toUpperCase(),
                onTap: () => context.router.push(MaterialViewerRoute(file: material)),
                // --- TEACHER SPECIFIC ACTIONS ---
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // AI Button
                    if (isGenerating)
                      const Padding(padding: EdgeInsets.all(8.0), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)))
                    else
                      IconButton(
                        icon: const Icon(Icons.auto_awesome_outlined),
                        color: theme.colorScheme.primary,
                        tooltip: "Generate Quiz",
                        onPressed: () => _handleGenerateQuiz(material),
                      ),
                    // Edit Button
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, color: Colors.grey),
                      onPressed: () => context.router.push(AddMaterialRoute(materialId: material.id)),
                    ),
                    // Delete Button
                    IconButton(
                      icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                      onPressed: () => _deleteMaterial(material),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}