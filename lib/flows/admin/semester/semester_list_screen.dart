// lib/flows/admin/semester/semester_list_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart';
import 'package:scholar_path/flows/admin/widgets/semester_card.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/semester_model.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class SemesterListScreen extends StatelessWidget {
  const SemesterListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final semesterService = context.read<SemesterService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Semesters'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => context.router.push(const AddSemesterRoute()),
          ),
        ],
      ),
      drawer: const CommonDrawer(), // Added drawer here too
      body: StreamBuilder<List<Semester>>(
        stream: semesterService.getAllSemestersStream(),
        builder: (context, semesterSnapshot) {
          if (semesterSnapshot.connectionState == ConnectionState.waiting) return const LoadingIndicator();
          if (!semesterSnapshot.hasData || semesterSnapshot.data!.isEmpty) {
            return const EmptyStateWidget(message: 'No semesters found.', icon: Icons.calendar_today);
          }

          final semesters = semesterSnapshot.data!..sort((a, b) => b.startDate.compareTo(a.startDate));

          // Nested Stream to count classes for each semester
          return StreamBuilder<List<ClassModel>>(
            stream: context.read<ClassService>().getAllClassesStream(),
            builder: (context, classSnapshot) {
              List<ClassModel> allClasses = classSnapshot.data ?? [];

              return ListView.builder(
                padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
                itemCount: semesters.length,
                itemBuilder: (context, index) {
                  final semester = semesters[index];
                  final classCount = allClasses.where((c) => c.semesterId == semester.id).length;

                  // Determine status
                  String status = "Active";
                  if (DateTime.now().isBefore(semester.startDate)) status = "Upcoming";
                  if (DateTime.now().isAfter(semester.endDate)) status = "Completed";

                  return SemesterCard(
                    semester: semester,
                    status: status,
                    classCount: classCount,
                    onDelete: () async {
                      await semesterService.deleteSemester(semester.id);
                    },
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