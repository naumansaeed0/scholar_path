// flows/admin/semester/semester_list_screen.dart
import 'package:auto_route/auto_route.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';

@RoutePage()
class SemesterListScreen extends StatelessWidget {
  const SemesterListScreen({super.key});

  Future<int> _getClassCount(String semesterId) async {
    final classes = await ClassService().getAllClasses();
    return classes.where((c) => c.semesterId == semesterId).length;
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Semesters'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.router.push(const AddSemesterRoute()),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: SemesterService().getAllSemestersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.school,
                    size: 64,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  Text(
                    'No semesters found',
                    style: AppFonts.titleLarge.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppConstants.smallSpacing),
                  Text(
                    'Create your first semester to get started',
                    style: AppFonts.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }
          
          final semesters = snapshot.data!.docs
              .map((doc) => Semester.fromMap(doc.data() as Map<String, dynamic>, doc.id))
              .toList()
            ..sort((a, b) => b.startDate.compareTo(a.startDate));
          
          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.screenPadding),
            itemCount: semesters.length,
            itemBuilder: (context, index) {
              final semester = semesters[index];
              return FutureBuilder(
                future: _getClassCount(semester.id),
                builder: (context, AsyncSnapshot<int> snapshot) {
                  final classCount = snapshot.data ?? 0;
                  
                  return Card(
                    elevation: AppConstants.cardElevation,
                    margin: const EdgeInsets.only(bottom: AppConstants.itemSpacing),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(AppConstants.itemSpacing),
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withOpacity(0.2),
                        child: Icon(
                          Icons.school,
                          color: AppColors.primary,
                        ),
                      ),
                      title: Text(
                        semester.name,
                        style: AppFonts.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: AppConstants.smallSpacing),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: AppConstants.smallSpacing),
                              Text(
                                "${_formatDate(semester.startDate)} - ${_formatDate(semester.endDate)}",
                                style: AppFonts.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.smallSpacing),
                          Row(
                            children: [
                              Icon(
                                Icons.class_,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: AppConstants.smallSpacing),
                              Text(
                                "$classCount classes",
                                style: AppFonts.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      trailing: Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      onTap: () {
                        // TODO: Navigate to semester detail screen
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Semester details for ${semester.name}"),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
