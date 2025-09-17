import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/semester_card.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/services/semester_service.dart';

@RoutePage()
class SemesterListScreen extends StatelessWidget {
  const SemesterListScreen({super.key});

  Future<void> _deleteSemester(BuildContext context, String semesterId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text(
          'Confirm Deletion',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to permanently delete this semester?',
          style: TextStyle(color: Colors.black87),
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
      await SemesterService().deleteSemester(semesterId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Semester deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = SemesterService();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Manage Semesters',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, size: 28),
            onPressed: () => context.router.push(AddSemesterRoute()),
            tooltip: 'Add new semester',
          ),
        ],
      ),
      body: StreamBuilder<List<Semester>>(
        stream: service.getAllSemesters(),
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
            return const Center(child: Text('No semesters available yet.'));
          }

          final semesters = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: semesters.length,
            itemBuilder: (context, index) {
              final semester = semesters[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: SemesterCard(
                  semester: semester,
                  onTap: () => context.router.push(AddSemesterRoute(semesterId: semester.id)),
                  onDelete: () => _deleteSemester(context, semester.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
