// lib/flows/student/dashboard/dashboard_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/routes/app_router.dart'; // Import router
import 'package:scholar_path/flows/student/view_models/dashboard_view_model.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/services/auth_service.dart';

@RoutePage()
class DashboardScreen extends StatefulWidget {
  final int initialIndex;
  const DashboardScreen({super.key, this.initialIndex = 0});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authService = context.read<AuthService>();
      final uid = authService.firebaseUser?.uid;
      if (uid != null) {
        context.read<DashboardViewModel>().loadCurrentStudent(uid);
      } else {
        print("⚠️ DashboardScreen: No authenticated user found!");
        context.router.replaceAll([const RoleSelectionRoute()]);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // This screen just manages the BottomNav.
    // We use AutoTabsRouter to handle the page switching.
    return AutoTabsRouter(
      // Define the routes for the tabs (must match app_router.dart)
      routes:  [
        HomeRoute(),
        const StudentMaterialListRoute(),
        const StudentQuizListRoute(),
        const PlannerRoute(),
        const ProfileRoute(),
      ],
      builder: (context, child) {
        // Get the TabsRouter from the context
        final tabsRouter = AutoTabsRouter.of(context);

        return Scaffold(
          body: Consumer<DashboardViewModel>(
            builder: (context, dashboardVM, _) {
              // Show loading overlay *over* the content
              if (dashboardVM.isLoading && dashboardVM.currentStudent == null) {
                return Center(
                  child: LoadingIndicator(color: theme.colorScheme.primary),
                );
              }
              // 'child' is the active page from the AutoTabsRouter
              return child;
            },
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: tabsRouter.activeIndex,
            onTap: (index) {
              // Let the router handle the navigation
              tabsRouter.setActiveIndex(index);
            },
            // Styling comes from AppTheme
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.menu_book_outlined),
                activeIcon: Icon(Icons.menu_book),
                label: 'Materials',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.quiz_outlined),
                activeIcon: Icon(Icons.quiz),
                label: 'Quizzes',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.calendar_today_outlined),
                activeIcon: Icon(Icons.calendar_today),
                label: 'Planner',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}