// lib/flows/admin/dashboard/admin_dashboard_screen.dart

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/core/responsive.dart';
import 'package:scholar_path/flows/admin/widgets/admin_action_card.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDashboardData();
    });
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
    // Fallback to "Admin" if name is missing
    final adminName = authService.appUser?.name ?? "Administrator";

    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Admin Dashboard"),
          centerTitle: true,
          elevation: 0, // Flat app bar for modern look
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

                      // --- Quick Actions Grid ---
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final columns = Responsive.columnsForWidth(constraints.maxWidth, min: 2, max: 4);
                          return GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: columns,
                            crossAxisSpacing: AppConstants.mediumSpacing,
                            mainAxisSpacing: AppConstants.mediumSpacing,
                            // --- UI FIX: 1.3 Aspect Ratio is standard "Card" shape ---
                            childAspectRatio: 1.3,
                            children: [
                              AdminActionCard(
                                title: "Students",
                                icon: Icons.people_outline,
                                onTap: () => context.router.push(const StudentListRoute()),
                                subtitle: "$_studentCount Total",
                              ),
                              AdminActionCard(
                                title: "Teachers",
                                icon: Icons.school_outlined,
                                onTap: () => context.router.push(const TeacherListRoute()),
                                subtitle: "$_teacherCount Total",
                              ),
                              AdminActionCard(
                                title: "Classes",
                                icon: Icons.class_outlined,
                                onTap: () => context.router.push(const ClassListRoute()),
                                subtitle: "$_classCount Active",
                              ),
                              AdminActionCard(
                                title: "Semesters",
                                icon: Icons.calendar_month_outlined,
                                onTap: () => context.router.push(const SemesterListRoute()),
                                subtitle: "$_semesterCount Total",
                              ),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: AppConstants.largeSpacing),

                      // --- Distribution Chart ---
                      Text("Statistics", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppConstants.mediumSpacing),
                      _buildPieChart(context),
                      const SizedBox(height: AppConstants.largeSpacing),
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
        _buildHeaderStat("Students", "$_studentCount", theme),
        _buildHeaderStat("Teachers", "$_teacherCount", theme),
        _buildHeaderStat("Classes", "$_classCount", theme),
      ],
    );
  }

  Widget _buildHeaderStat(String label, String value, ThemeData theme) {
    return Column(
      children: [
        Text(value, style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.onPrimary, fontWeight: FontWeight.bold)),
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
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: [
                PieChartSectionData(
                  value: _studentCount.toDouble(),
                  color: Colors.blueAccent,
                  title: "$_studentCount",
                  radius: 50,
                  titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                PieChartSectionData(
                  value: _teacherCount.toDouble(),
                  color: Colors.green,
                  title: "$_teacherCount",
                  radius: 50,
                  titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}