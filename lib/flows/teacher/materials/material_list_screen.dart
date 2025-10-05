import 'package:auto_route/auto_route.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/flows/teacher/widgets/material_card.dart';

@RoutePage()
class MaterialListScreen extends StatelessWidget {
  const MaterialListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Materials", style: AppFonts.titleLarge),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              context.router.push(AddMaterialRoute());
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: MaterialService().getAllMaterialsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No materials uploaded yet.\nTap + to add one.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final materials = snapshot.data!.docs
              .map((doc) => MaterialModel.fromMap(
                  doc.data() as Map<String, dynamic>, doc.id))
              .toList();

          return RefreshIndicator(
            onRefresh: () async {},
            child: ListView.builder(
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
                onDelete: () async {
                  await MaterialService().deleteMaterial(material.id);
                },
              );
            },
            ),
          );
        },
      ),
    );
  }
}
