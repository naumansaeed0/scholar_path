import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:scholar_path/flows/student/dashboard/home/home_screen.dart';
import 'package:scholar_path/flows/student/dashboard/profile/profile_screen.dart';
import 'package:scholar_path/flows/student/dashboard/quiz/quiz_list_screen.dart';
import 'package:scholar_path/flows/student/dashboard/study_material_screen/study_material_screen.dart';
import 'package:scholar_path/flows/student/view_models/dashboard_view_model.dart';
import 'package:auto_route/auto_route.dart';

@RoutePage()
class DashboardScreen extends StatefulWidget {
  final int initialIndex;
  const DashboardScreen({super.key, this.initialIndex = 0});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        context.read<DashboardViewModel>().loadCurrentStudent(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardViewModel>(
      builder: (context, dashboardVM, _) {
        if (dashboardVM.isLoading || dashboardVM.currentStudent == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        Widget body;
        switch (_currentIndex) {
          case 0:
            body = HomeScreen(
              onNavigateToTab: (index) => setState(() => _currentIndex = index),
            );
            break;
          case 1:
            body = const StudyMaterialScreen();
            break;
          case 2:
            body = const QuizListScreen();
            break;
          case 3:
          default:
            body = const ProfileScreen();
        }

        return Scaffold(
          body: body,
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.book),
                label: 'Materials',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.quiz),
                label: 'Quizzes',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}
