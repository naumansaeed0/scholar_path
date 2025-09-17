// lib/screens/admin/class_list_screen.dart
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/flows/admin/widgets/class_card.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/core/routes/app_router.dart';

@RoutePage()
class ClassListScreen extends StatelessWidget {
  const ClassListScreen({super.key});

  Future<void> _deleteClass(BuildContext context, String classId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Confirm Deletion', style: AppFonts.titleLarge),
        content: const Text(
          'Are you sure you want to delete this class?',
          style: AppFonts.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.primary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ClassService().deleteClass(classId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Class deleted successfully'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = ClassService();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Manage Classes',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        elevation: 4.0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, size: 28),
            onPressed: () => context.router.push(AddClassRoute()),
            tooltip: 'Add new class',
          ),
        ],
      ),
      body: StreamBuilder<List<ClassModel>>(
        stream: service.getAllClasses(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Something went wrong', style: TextStyle(color: Colors.red)),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.school_outlined, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  const Text('No classes available yet.', style: AppFonts.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    'Tap the "+" icon to add one.',
                    style: AppFonts.bodyMedium.copyWith(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          final classes = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: classes.length,
            itemBuilder: (context, index) {
              final classModel = classes[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: ClassCard(
                  classData: classModel,
                  onTap: () => context.router.push(AddClassRoute(classId: classModel.id)),
                  onDelete: () => _deleteClass(context, classModel.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
