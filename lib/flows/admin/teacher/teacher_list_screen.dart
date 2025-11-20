// lib/flows/admin/teacher/teacher_list_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart';
import 'package:scholar_path/flows/admin/widgets/teacher_card.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/teacher_model.dart';
import 'package:scholar_path/services/teacher_service.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class TeacherListScreen extends StatelessWidget {
  const TeacherListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final teacherService = context.read<TeacherService>();

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Teachers"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.router.push(const AddTeacherRoute()),
          ),
        ],
      ),
        drawer: const CommonDrawer(),
      body: StreamBuilder<List<Teacher>>(
        stream: teacherService.getAllTeachersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingIndicator();
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const EmptyStateWidget(message: "No teachers found.", icon: Icons.school_outlined);
          }

          final teachers = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
            itemCount: teachers.length,
            itemBuilder: (context, index) {
              final teacher = teachers[index];
              return TeacherCard(
                teacher: teacher,
                onDelete: () async {
                  await teacherService.deleteTeacher(teacher.id);
                },
              );
            },
          );
        },
      ),
    );
  }
}