import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/widgets/teacher/teacher_action_card.dart';

@RoutePage()
class TeacherDashboardScreen extends StatelessWidget {
  const TeacherDashboardScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    // TODO: Implement Firebase Auth logout
    // await FirebaseAuth.instance.signOut();
    context.router.replaceAll([const LoginRoute()]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Teacher Dashboard",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        elevation: 4.0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, size: 28),
            onPressed: () => _logout(context),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Hello, Teacher!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'What would you like to do today?',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 32),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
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