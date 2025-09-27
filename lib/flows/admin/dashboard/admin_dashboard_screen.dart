import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/services/teacher_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/semester_service.dart';

@RoutePage()
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AuthService _authService = AuthService();
  final StudentService _studentService = StudentService();
  final TeacherService _teacherService = TeacherService();
  final ClassService _classService = ClassService();
  final SemesterService _semesterService = SemesterService();

  int _studentCount = 0;
  int _teacherCount = 0;
  int _classCount = 0;
  int _semesterCount = 0;

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final students = await _studentService.getAllStudents();
      final teachers = await _teacherService.getAllTeachers();
      final classes = await _classService.getAllClasses();
      final semesters = await _semesterService.getAllSemesters();

      setState(() {
        _studentCount = students.length;
        _teacherCount = teachers.length;
        _classCount = classes.length;
        _semesterCount = semesters.length;
        _loading = false;
      });
    } catch (e) {
      debugPrint("❌ Dashboard load error: $e");
      setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    await _authService.signOut();
    if (mounted) {
      context.router.replaceAll([const AdminLoginRoute()]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        elevation: 4,
      ),
      drawer: _buildDrawer(context),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
        onRefresh: _loadDashboardData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatsCards(),
              const SizedBox(height: 30),
              Text("Student Distribution", style: AppFonts.titleLarge),
              const SizedBox(height: 15),
              _buildPieChart(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: AppColors.primary),
            child: Row(
              children: [
                Icon(Icons.admin_panel_settings_rounded,
                    size: 50, color: Colors.white),
                SizedBox(width: 12),
                Text("Admin Panel",
                    style: AppFonts.bodySmall,)
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.people, color: AppColors.primary),
            title: const Text("Students"),
            onTap: () => context.router.push(const StudentListRoute()),
          ),
          ListTile(
            leading: const Icon(Icons.person, color: AppColors.primary),
            title: const Text("Teachers"),
            onTap: () => context.router.push(const TeacherListRoute()),
          ),
          ListTile(
            leading: const Icon(Icons.class_, color: AppColors.primary),
            title: const Text("Classes"),
            onTap: () => context.router.push(const ClassListRoute()),
          ),
          ListTile(
            leading: const Icon(Icons.school, color: AppColors.primary),
            title: const Text("Semesters"),
            onTap: () => context.router.push(const SemesterListRoute()),
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings, color: AppColors.primary),
            title: const Text("Settings"),
            onTap: () => context.router.push(const AdminSettingsRoute()),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout",
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            onTap: _logout,
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildStatCard("Students", _studentCount, Icons.people, Colors.blue),
        _buildStatCard("Teachers", _teacherCount, Icons.person, Colors.green),
        _buildStatCard("Classes", _classCount, Icons.class_, Colors.orange),
        _buildStatCard("Semesters", _semesterCount, Icons.school, Colors.purple),
      ],
    );
  }

  Widget _buildStatCard(String title, int count, IconData icon, Color color) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 10),
            Text(count.toString(),
                style: AppFonts.displayMedium.copyWith(color: color)),
            const SizedBox(height: 5),
            Text(title, style: AppFonts.bodyMedium),
          ],
        ),
      ),
    );
  }

  Widget _buildPieChart() {
    if (_studentCount == 0 && _teacherCount == 0) {
      return const Center(child: Text("Not enough data for chart"));
    }

    return SizedBox(
      height: 250,
      child: PieChart(
        PieChartData(
          borderData: FlBorderData(show: false),
          sections: [
            PieChartSectionData(
              value: _studentCount.toDouble(),
              color: Colors.blue,
              title: "Students\n$_studentCount",
              radius: 80,
              titleStyle: AppFonts.bodySmall.copyWith(color: Colors.white),
            ),
            PieChartSectionData(
              value: _teacherCount.toDouble(),
              color: Colors.green,
              title: "Teachers\n$_teacherCount",
              radius: 80,
              titleStyle: AppFonts.bodySmall.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
