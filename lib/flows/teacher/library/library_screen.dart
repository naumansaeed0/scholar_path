import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/flows/teacher/widgets/library_material_card.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/services/material_service.dart';


@RoutePage()
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Library"),
          backgroundColor: AppColors.primary,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: "Pending"),
              Tab(text: "Published"),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _PendingMaterialsView(),
            _PublishedMaterialsView(),
          ],
        ),
      ),
    );
  }
}

class _PendingMaterialsView extends StatelessWidget {
  const _PendingMaterialsView();

  @override
  Widget build(BuildContext context) {
    final service = MaterialService();

    return FutureBuilder<List<MaterialModel>>(
      future: service.getAllMaterials(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text("Error loading materials"));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final materials = snapshot.data!;
        if (materials.isEmpty) {
          return const Center(child: Text("No pending materials."));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: materials.length,
          itemBuilder: (context, index) {
            final material = materials[index];
            return LibraryMaterialCard(
              material: material,
              onApprove: () async {
                await service.approveMaterial(material.id);
                (context as Element).markNeedsBuild();
              },
              onDelete: () async {
                await service.deleteMaterial(material.id);
                (context as Element).markNeedsBuild();
              },
            );
          },
        );
      },
    );
  }
}

class _PublishedMaterialsView extends StatelessWidget {
  const _PublishedMaterialsView();

  @override
  Widget build(BuildContext context) {
    final service = MaterialService();

    return FutureBuilder<List<MaterialModel>>(
      future: service.getAllMaterials(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text("Error loading materials"));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final materials = snapshot.data!;
        if (materials.isEmpty) {
          return const Center(child: Text("No published materials yet."));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: materials.length,
          itemBuilder: (context, index) {
            final material = materials[index];
            return LibraryMaterialCard(material: material);
          },
        );
      },
    );
  }
}
