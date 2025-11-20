// lib/flows/teacher/materials/material_list_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart'; // Re-use admin widget
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/flows/student/widgets/material_card.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class MaterialListScreen extends StatelessWidget {
  const MaterialListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final materialService = context.read<MaterialService>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(

        centerTitle: true,
        title: const Text("Manage Materials"),

        // Style from theme
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Add Material',
            onPressed: () {
              context.router.push(AddMaterialRoute());
            },
          ),
        ],
      ),
      drawer: const CommonDrawer(),
      body: StreamBuilder<List<MaterialModel>>(
        stream: materialService.getAllMaterialsStream(), // Use refactored stream
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator();
          }

          if (snapshot.hasError) {
            return Center(
                child: Text('Error: ${snapshot.error}',
                    style: theme.textTheme.bodyLarge
                        ?.copyWith(color: theme.colorScheme.error)));
          }

          final materials = snapshot.data ?? [];

          if (materials.isEmpty) {
            return const EmptyStateWidget(
              message: "No materials uploaded yet.\nTap + to add one.",
              icon: Icons.menu_book_outlined,
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              // Streams refresh automatically, but this provides a manual way
              // In a full app, you might trigger a re-fetch in a ViewModel
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
              itemCount: materials.length,
              itemBuilder: (context, index) {
                final material = materials[index];

                return MaterialCard(
                  title: material.title,
                  subtitle: material.description,
                  type: material.fileUrl?.split('.').last.toUpperCase(),
                  onTap: () {
                    // Navigate to viewer
                    context.router.push(MaterialViewerRoute(file: material));
                  },
                  // Custom trailing for Edit/Delete
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit_outlined, color: theme.colorScheme.primary),
                        onPressed: () {
                          context.router.push(AddMaterialRoute(materialId: material.id));
                        },
                        tooltip: "Edit",
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                        onPressed: () => _deleteMaterial(context, materialService, material),
                        tooltip: "Delete",
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _deleteMaterial(BuildContext context, MaterialService service, MaterialModel material) async {
    final bool? confirmed = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: Text('Are you sure you want to delete "${material.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            child: Text('Delete', style: TextStyle(color: Theme.of(context).colorScheme.onError)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await service.deleteMaterial(material.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Material deleted'), backgroundColor: AppColors.success),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Theme.of(context).colorScheme.error),
        );
      }
    }
  }
}