import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/screens/dashboard/home/home_screen.dart';
import 'package:scholar_path/screens/dashboard/quiz/quiz_list_screen.dart';
import 'package:scholar_path/screens/dashboard/profile/profile_screen.dart';
import 'package:scholar_path/screens/dashboard/study_material_screen/study_material_screen.dart';
import 'package:scholar_path/view_models/dashboard_view_model.dart';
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
    // Note: HomeScreen now might need to be adapted if onNavigateToTab was crucial
    // and isn't handled by the ViewModel or another mechanism.
    _tabs = [
      HomeScreen(onNavigateToTab: (index) => Provider.of<DashboardViewModel>(context, listen: false).setCurrentIndex(index)),
      const StudyMaterialScreen(),
      const QuizListScreen(),
      const ProfileScreen(), // ProfileScreen is now Scaffold-less
    ];
  }

  bool useRail(BuildContext context) => MediaQuery.of(context).size.width >= 800;

  @override
  Widget build(BuildContext context) {
    final dashboardViewModel = Provider.of<DashboardViewModel>(context);
    final Color selectedColor = Theme.of(context).colorScheme.primary;
    final bool showRail = useRail(context);

    Widget navigation;
    if (showRail) {
      navigation = NavigationRail(
        selectedIndex: dashboardViewModel.currentIndex,
        onDestinationSelected: (index) => dashboardViewModel.setCurrentIndex(index),
        labelType: NavigationRailLabelType.all,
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
            icon: Stack(
              children: [
                const Icon(Icons.quiz_outlined),
                if (dashboardViewModel.quizBadgeCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: _Badge(count: dashboardViewModel.quizBadgeCount),
                  ),
              ],
            ),
            selectedIcon: Stack(
              children: [
                const Icon(Icons.quiz),
                if (dashboardViewModel.quizBadgeCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: _Badge(count: dashboardViewModel.quizBadgeCount),
                  ),
              ],
            ),
            label: const Text('Quizzes'),
          ),
          const NavigationRailDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: Text('Profile'),
          ),
        ],
        selectedIconTheme: IconThemeData(color: selectedColor, size: 30),
        unselectedIconTheme: const IconThemeData(size: 26),
      );
    } else {
      navigation = BottomNavigationBar(
        currentIndex: dashboardViewModel.currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: selectedColor,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal),
        showUnselectedLabels: true,
        onTap: (index) => dashboardViewModel.setCurrentIndex(index),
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
            icon: Stack(
              children: [
                const Icon(Icons.quiz_outlined),
                if (dashboardViewModel.quizBadgeCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: _Badge(count: dashboardViewModel.quizBadgeCount),
                  ),
              ],
            ),
            activeIcon: Stack(
              children: [
                const Icon(Icons.quiz),
                if (dashboardViewModel.quizBadgeCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: _Badge(count: dashboardViewModel.quizBadgeCount),
                  ),
              ],
            ),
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
        if (showRail)
          navigation,
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: IndexedStack(
                  index: dashboardViewModel.currentIndex,
                  children: _tabs,
                ),
              ),
              if (!showRail) // Bottom navigation bar for mobile
                navigation,
            ],
          ),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final int count;
  const _Badge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(8),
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
    );
  }
}
