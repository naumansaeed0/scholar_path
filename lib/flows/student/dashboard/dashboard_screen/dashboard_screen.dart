import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/flows/student/dashboard/home/home_screen.dart';
import 'package:scholar_path/flows/student/dashboard/profile/profile_screen.dart';
import 'package:scholar_path/flows/student/dashboard/quiz/quiz_list_screen.dart';
import 'package:scholar_path/flows/student/dashboard/study_material_screen/study_material_screen.dart';
import 'package:scholar_path/flows/student/view_models/dashboard_view_model.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:auto_route/auto_route.dart';

@RoutePage()
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = [
      HomeScreen(
        onNavigateToTab: (index) =>
            context.read<DashboardViewModel>().setCurrentIndex(index),
      ),
      const StudyMaterialScreen(),
      const QuizListScreen(),
      const ProfileScreen(),
    ];
  }

  bool useRail(BuildContext context) => MediaQuery.of(context).size.width >= 800;

  @override
  Widget build(BuildContext context) {
    final dashboardVM = context.watch<DashboardViewModel>();
    const selectedColor = AppColors.primary;
    final showRail = useRail(context);

    Widget navigation;
    if (showRail) {
      navigation = NavigationRail(
        selectedIndex: dashboardVM.currentIndex,
        onDestinationSelected: dashboardVM.setCurrentIndex,
        labelType: NavigationRailLabelType.all,
        selectedIconTheme: IconThemeData(color: selectedColor, size: 30),
        unselectedIconTheme: const IconThemeData(size: 26),
        destinations: [
          const NavigationRailDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: Text('Home'),
          ),
          const NavigationRailDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: Text('Materials'),
          ),
          NavigationRailDestination(
            icon: _QuizIconBadge(count: dashboardVM.quizBadgeCount, outline: true),
            selectedIcon: _QuizIconBadge(count: dashboardVM.quizBadgeCount, outline: false),
            label: const Text('Quizzes'),
          ),
          const NavigationRailDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: Text('Profile'),
          ),
        ],
      );
    } else {
      navigation = BottomNavigationBar(
        currentIndex: dashboardVM.currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: selectedColor,
        unselectedItemColor: Colors.grey,
        onTap: dashboardVM.setCurrentIndex,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            activeIcon: Icon(Icons.menu_book),
            label: 'Materials',
          ),
          BottomNavigationBarItem(
            icon: _QuizIconBadge(count: dashboardVM.quizBadgeCount, outline: true),
            activeIcon: _QuizIconBadge(count: dashboardVM.quizBadgeCount, outline: false),
            label: 'Quizzes',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      );
    }

    return Row(
      children: [
        if (showRail) navigation,
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: IndexedStack(
                  index: dashboardVM.currentIndex,
                  children: _tabs,
                ),
              ),
              if (!showRail) navigation,
            ],
          ),
        ),
      ],
    );
  }
}

class _QuizIconBadge extends StatelessWidget {
  final int count;
  final bool outline;
  const _QuizIconBadge({required this.count, required this.outline});

  @override
  Widget build(BuildContext context) {
    final icon = outline ? Icons.quiz_outlined : Icons.quiz;
    return Stack(
      children: [
        Icon(icon),
        if (count > 0)
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              padding: const EdgeInsets.all(AppConstants.smallSpacing / 2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
              ),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Center(
                child: Text(
                  '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
