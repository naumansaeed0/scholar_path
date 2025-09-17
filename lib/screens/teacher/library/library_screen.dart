import 'package:auto_route/auto_route.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/widgets/teacher/library_material_card.dart';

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
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('materials')
          .where('approved', isEqualTo: false)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text("Error loading materials"));
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final materials = snapshot.data!.docs;

        if (materials.isEmpty) {
          return const Center(child: Text("No pending materials."));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: materials.length,
          itemBuilder: (context, index) {
            final material = materials[index].data() as Map<String, dynamic>;

            return LibraryMaterialCard(
              materialData: material,
              onApprove: () {
                FirebaseFirestore.instance
                    .collection('materials')
                    .doc(materials[index].id)
                    .update({'approved': true, 'publishedAt': FieldValue.serverTimestamp()});
              },
              onDelete: () {
                FirebaseFirestore.instance
                    .collection('materials')
                    .doc(materials[index].id)
                    .delete();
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
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('materials')
          .where('approved', isEqualTo: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text("Error loading materials"));
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final materials = snapshot.data!.docs;

        if (materials.isEmpty) {
          return const Center(child: Text("No published materials yet."));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: materials.length,
          itemBuilder: (context, index) {
            final material = materials[index].data() as Map<String, dynamic>;

            return LibraryMaterialCard(materialData: material);
          },
        );
      },
    );
  }
}
