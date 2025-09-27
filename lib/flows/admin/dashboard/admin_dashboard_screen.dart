import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/flows/admin/widgets/admin_action_card.dart';
import 'package:fl_chart/fl_chart.dart';


@RoutePage()
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        elevation: AppConstants.appBarElevation,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              // TODO: Implement proper logout
              context.router.replace(const AdminLoginRoute());
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: AppColors.primary),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text('Admin Menu', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard_rounded),
              title: const Text('Dashboard'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.school_rounded),
              title: const Text('Classes'),
              onTap: () => context.router.push(const ClassListRoute()),
            ),
            ListTile(
              leading: const Icon(Icons.person_rounded),
              title: const Text('Teachers'),
              onTap: () => context.router.push(const TeacherListRoute()),
            ),
            ListTile(
              leading: const Icon(Icons.group_rounded),
              title: const Text('Students'),
              onTap: () => context.router.push(const StudentListRoute()),
            ),
            ListTile(
              leading: const Icon(Icons.calendar_month_rounded),
              title: const Text('Semesters'),
              onTap: () => context.router.push(const SemesterListRoute()),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPaddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: AppFonts.headlineLarge.copyWith(color: AppColors.primary),
            ),
            const SizedBox(height: AppConstants.itemSpacing),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: AppConstants.screenPadding,
                mainAxisSpacing: AppConstants.screenPadding,
                children: [
                  AdminActionCard(
                    title: 'Manage Classes',
                    icon: Icons.school_rounded,
                    onTap: () => context.router.push(const ClassListRoute()),
                  ),
                  AdminActionCard(
                    title: 'Manage Teachers',
                    icon: Icons.person_rounded,
                    onTap: () => context.router.push(const TeacherListRoute()),
                  ),
                  AdminActionCard(
                    title: 'Manage Semesters',
                    icon: Icons.calendar_month_rounded,
                    onTap: () => context.router.push(const SemesterListRoute()),
                  ),
                  AdminActionCard(
                    title: 'View Students',
                    icon: Icons.group_rounded,
                    onTap: () => context.router.push(const StudentListRoute()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.screenPadding),
            Text('Analytics', style: AppFonts.headlineLarge),
            const SizedBox(height: AppConstants.itemSpacing),
            SizedBox(
              height: 220,
              child: Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: LineChart(
                    LineChartData(
                      titlesData: const FlTitlesData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          isCurved: true,
                          color: AppColors.primary,
                          barWidth: 3,
                          spots: const [
                            FlSpot(0, 2),
                            FlSpot(1, 2.8),
                            FlSpot(2, 2.2),
                            FlSpot(3, 3.5),
                            FlSpot(4, 4),
                            FlSpot(5, 3.2),
                            FlSpot(6, 4.5),
                          ],
                        ),
                      ],
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
