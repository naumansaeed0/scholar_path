import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/flows/teacher/widgets/material_card.dart';

@RoutePage()
class MaterialListScreen extends StatelessWidget {
  const MaterialListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = MaterialService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Materials"),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              context.router.push(AddMaterialRoute());
            },
          ),
        ],
      ),
      body: StreamBuilder<List<MaterialModel>>(
        stream: service.getAllMaterials(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Something went wrong."));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final materials = snapshot.data!;
          if (materials.isEmpty) {
            return const Center(
              child: Text(
                "No materials uploaded yet.\nTap + to add one.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: materials.length,
            itemBuilder: (context, index) {
              final material = materials[index];

              return MaterialCard(
                material: material,
                onEdit: () {
                  context.router.push(
                    AddMaterialRoute(materialId: material.id),
                  );
                },
                onDelete: () => service.deleteMaterial(material.id),
              );
            },
          );
        },
      ),
    );
  }
}
