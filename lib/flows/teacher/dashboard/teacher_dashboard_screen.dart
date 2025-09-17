import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/teacher/widgets/teacher_action_card.dart';

@RoutePage()
class TeacherDashboardScreen extends StatelessWidget {
  const TeacherDashboardScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    // TODO: Replace with Firebase Auth logout
    // await FirebaseAuth.instance.signOut();
    context.router.replaceAll([const TeacherLoginRoute()]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Teacher Dashboard", style: AppFonts.titleLarge),
        backgroundColor: AppColors.primary,
        elevation: AppConstants.appBarElevation,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, size: 28),
            onPressed: () => _logout(context),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.screenPaddingLarge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Hello, Teacher!', style: AppFonts.headlineLarge),
              const SizedBox(height: AppConstants.smallSpacing),
              Text(
                'What would you like to do today?',
                style: AppFonts.bodyMedium.copyWith(color: Colors.grey[600]),
              ),
              const SizedBox(height: AppConstants.screenPaddingLarge),

              // Grid Actions
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppConstants.itemSpacing,
                  mainAxisSpacing: AppConstants.itemSpacing,
                ),
                children: [
                  TeacherActionCard(
                    title: "Manage Students",
                    icon: Icons.group_outlined,
                    onTap: () => context.router.push(const StudentListTeacherRoute()),
                  ),
                  TeacherActionCard(
                    title: "Manage Materials",
                    icon: Icons.menu_book_outlined,
                    onTap: () => context.router.push(const MaterialListRoute()),
                  ),
                  TeacherActionCard(
                    title: "Manage Quizzes",
                    icon: Icons.quiz_outlined,
                    onTap: () => context.router.push(const QuizListTeacherRoute()),
                  ),
                  TeacherActionCard(
                    title: "Library",
                    icon: Icons.library_books_outlined,
                    onTap: () => context.router.push(const LibraryRoute()),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
