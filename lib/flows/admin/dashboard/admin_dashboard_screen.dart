// lib/flows/admin/dashboard/admin_dashboard_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/core/responsive.dart'; // Import the helper
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/services/teacher_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/semester_service.dart';
import 'package:scholar_path/widgets/common/app_action_card.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _studentCount = 0;
  int _teacherCount = 0;
  int _classCount = 0;
  int _semesterCount = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDashboardData());
  }

  Future<void> _loadDashboardData() async {
    if (!mounted) return;
    setState(() => _loading = true);

    try {
      final results = await Future.wait([
        context.read<StudentService>().getAllStudents(),
        context.read<TeacherService>().getAllTeachers(),
        context.read<ClassService>().getAllClasses(),
        context.read<SemesterService>().getAllSemesters(),
      ]);

      if (mounted) {
        setState(() {
          _studentCount = results[0].length;
          _teacherCount = results[1].length;
          _classCount = results[2].length;
          _semesterCount = results[3].length;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint("❌ Dashboard load error: $e");
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authService = context.watch<AuthService>();
    final adminName = authService.appUser?.name ?? "Administrator";
    final size = MediaQuery.of(context).size;

    // --- RESPONSIVE LOGIC ---
    // This allows 3 or 4 columns on large screens, significantly reducing card size.
    final int crossAxisCount = Responsive.columnsForWidth(size.width, min: 2, max: 4);
    final double childAspectRatio = 1.1; // Safer, denser card shape (1:1.1)

    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Admin Dashboard"),
          centerTitle: true,
          elevation: 0,
        ),
        drawer: const CommonDrawer(),
        body: _loading
            ? const LoadingIndicator()
            : RefreshIndicator(
          onRefresh: _loadDashboardData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- Welcome Banner ---
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppConstants.largeSpacing),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Welcome back,",
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onPrimary.withOpacity(0.8),
                        ),
                      ),
                      Text(
                        adminName,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                      const SizedBox(height: AppConstants.mediumSpacing),
                      _buildSummaryRow(theme),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(AppConstants.screenPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppConstants.mediumSpacing),
                      Text(
                        "Management",
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: AppConstants.mediumSpacing),

                      // --- Quick Actions Grid (Fixed Aspect Ratio, Adaptive Columns) ---
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: AppConstants.mediumSpacing,
                        mainAxisSpacing: AppConstants.mediumSpacing,
                        childAspectRatio: childAspectRatio,
                        children: [
                          AppActionCard(
                            title: "Students",
                            icon: Icons.people_outline,
                            onTap: () => context.router.push(const StudentListRoute()),
                            subtitle: "$_studentCount Total",
                          ),
                          AppActionCard(
                            title: "Teachers",
                            icon: Icons.school_outlined,
                            onTap: () => context.router.push(const TeacherListRoute()),
                            subtitle: "$_teacherCount Total",
                          ),
                          AppActionCard(
                            title: "Classes",
                            icon: Icons.class_outlined,
                            onTap: () => context.router.push(const ClassListRoute()),
                            subtitle: "$_classCount Active",
                          ),
                          AppActionCard(
                            title: "Semesters",
                            icon: Icons.calendar_month_outlined,
                            onTap: () => context.router.push(const SemesterListRoute()),
                            subtitle: "$_semesterCount Total",
                          ),
                        ],
                      ),

                      const SizedBox(height: AppConstants.largeSpacing),

                      // --- Distribution Chart ---
                      Text("User Statistics", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppConstants.mediumSpacing),
                      _buildPieChart(context),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Expanded(child: _buildHeaderStat("Students", "$_studentCount", theme)),
        Expanded(child: _buildHeaderStat("Teachers", "$_teacherCount", theme)),
        Expanded(child: _buildHeaderStat("Classes", "$_classCount", theme)),
      ],
    );
  }

  Widget _buildHeaderStat(String label, String value, ThemeData theme) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.onPrimary, fontWeight: FontWeight.bold)),
        ),
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onPrimary.withOpacity(0.8))),
      ],
    );
  }

  Widget _buildPieChart(BuildContext context) {
    if (_studentCount == 0 && _teacherCount == 0) {
      return Card(
        elevation: 0,
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        child: const Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: Text("Not enough data for chart")),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: 1.7,
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 30,
                    sections: [
                      PieChartSectionData(
                        value: _studentCount.toDouble(),
                        color: Colors.blueAccent,
                        radius: 40,
                        showTitle: false,
                      ),
                      PieChartSectionData(
                        value: _teacherCount.toDouble(),
                        color: Colors.green,
                        radius: 40,
                        showTitle: false,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLegendItem(Colors.blueAccent, "Students: $_studentCount"),
                    const SizedBox(height: 8),
                    _buildLegendItem(Colors.green, "Teachers: $_teacherCount"),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Flexible(child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}