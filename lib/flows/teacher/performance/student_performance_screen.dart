import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:fl_chart/fl_chart.dart';

@RoutePage()
class StudentPerformanceScreen extends StatefulWidget {
  final String? classId;
  final String? studentId;
  final String? quizId;
  
  const StudentPerformanceScreen({
    super.key,
    this.classId,
    this.studentId,
    this.quizId,
  });

  @override
  State<StudentPerformanceScreen> createState() => _StudentPerformanceScreenState();
}

class _StudentPerformanceScreenState extends State<StudentPerformanceScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final ClassService _classService = ClassService();
  final StudentService _studentService = StudentService();
  final QuizService _quizService = QuizService();

  late TabController _tabController;
  List<ClassModel> _teacherClasses = [];
  List<Student> _students = [];
  List<QuizModel> _quizzes = [];
  ClassModel? _selectedClass;
  Student? _selectedStudent;
  QuizModel? _selectedQuiz;
  bool _loading = true;

  // Performance data
  Map<String, List<Map<String, dynamic>>> _performanceData = {};
  Map<String, double> _averageScores = {};
  Map<String, int> _attemptCounts = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadInitialData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        // Load teacher's classes
        final classes = await _classService.getClassesByTeacher(user.uid);
        setState(() => _teacherClasses = classes);
        
        // Set initial selections if provided
        if (widget.classId != null) {
          _selectedClass = classes.firstWhere(
            (c) => c.id == widget.classId,
            orElse: () => classes.isNotEmpty ? classes.first : ClassModel(
              id: '',
              name: 'No Class',
              semesterId: '',
              teacherId: '',
              studentIds: [],
              quizIds: [],
              materialIds: [],
              createdAt: DateTime.now(),
              archived: false,
            ),
          );
        }
        
        if (_selectedClass != null) {
          await _loadClassData();
        }
        
        setState(() => _loading = false);
      }
    } catch (e) {
      debugPrint("Error loading initial data: $e");
      setState(() => _loading = false);
    }
  }

  Future<void> _loadClassData() async {
    if (_selectedClass == null) return;
    
    try {
      // Load students
      final List<Student> students = [];
      for (final studentId in _selectedClass!.studentIds) {
        final student = await _studentService.getStudentById(studentId);
        if (student != null) {
          students.add(student);
        }
      }
      
      // Load quizzes
      final List<QuizModel> quizzes = [];
      for (final quizId in _selectedClass!.quizIds) {
        final quiz = await _quizService.getQuiz(quizId);
        if (quiz != null) {
          quizzes.add(quiz);
        }
      }
      
      setState(() {
        _students = students;
        _quizzes = quizzes;
      });
      
      // Load performance data
      await _loadPerformanceData();
    } catch (e) {
      debugPrint("Error loading class data: $e");
    }
  }

  Future<void> _loadPerformanceData() async {
    // TODO: Implement actual performance data loading from Firestore
    // For now, we'll create mock data to demonstrate the UI
    
    final Map<String, List<Map<String, dynamic>>> mockData = {};
    final Map<String, double> mockAverages = {};
    final Map<String, int> mockAttempts = {};
    
    for (final student in _students) {
      final List<Map<String, dynamic>> studentData = [];
      double totalScore = 0;
      int attemptCount = 0;
      
      for (final quiz in _quizzes) {
        // Mock performance data
        final score = (70 + (student.name.hashCode % 30)).toDouble();
        final attemptDate = DateTime.now().subtract(Duration(days: quiz.id.hashCode % 30));
        
        studentData.add({
          'quizId': quiz.id,
          'quizTitle': quiz.title,
          'score': score,
          'maxScore': 100.0,
          'attemptDate': attemptDate,
          'timeSpent': 15 + (quiz.id.hashCode % 20), // minutes
        });
        
        totalScore += score;
        attemptCount++;
      }
      
      mockData[student.id] = studentData;
      mockAverages[student.id] = attemptCount > 0 ? totalScore / attemptCount : 0.0;
      mockAttempts[student.id] = attemptCount;
    }
    
    setState(() {
      _performanceData = mockData;
      _averageScores = mockAverages;
      _attemptCounts = mockAttempts;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Performance"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: "Overview", icon: Icon(Icons.analytics)),
            Tab(text: "Students", icon: Icon(Icons.people)),
            Tab(text: "Quizzes", icon: Icon(Icons.quiz)),
          ],
        ),
      ),
      drawer: _buildDrawer(context),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildFilterSection(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildOverviewTab(),
                      _buildStudentsTab(),
                      _buildQuizzesTab(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.screenPadding),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        border: Border(
          bottom: BorderSide(color: AppColors.primary.withOpacity(0.2)),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.filter_list, color: AppColors.primary),
              const SizedBox(width: AppConstants.smallSpacing),
              Text(
                "Filter by class:",
                style: AppFonts.bodyMedium.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: AppConstants.smallSpacing),
              Expanded(
                child: DropdownButtonFormField<ClassModel>(
                  value: _selectedClass,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  hint: const Text("Select Class"),
                  items: _teacherClasses.map((classModel) {
                    return DropdownMenuItem(
                      value: classModel,
                      child: Text(classModel.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedClass = value;
                    });
                    _loadClassData();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    if (_selectedClass == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.analytics, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: AppConstants.mediumSpacing),
            Text(
              "Select a class to view performance analytics",
              style: AppFonts.titleLarge.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Class Overview Card
          Card(
            elevation: AppConstants.cardElevation,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Class Overview",
                    style: AppFonts.titleLarge.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatItem(
                          "Students",
                          _students.length.toString(),
                          Icons.people,
                          Colors.blue,
                        ),
                      ),
                      Expanded(
                        child: _buildStatItem(
                          "Quizzes",
                          _quizzes.length.toString(),
                          Icons.quiz,
                          Colors.green,
                        ),
                      ),
                      Expanded(
                        child: _buildStatItem(
                          "Avg Score",
                          _calculateClassAverage().toStringAsFixed(1),
                          Icons.trending_up,
                          Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppConstants.mediumSpacing),

          // Performance Chart
          Card(
            elevation: AppConstants.cardElevation,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Average Scores by Student",
                    style: AppFonts.titleLarge.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  SizedBox(
                    height: 300,
                    child: _buildPerformanceChart(),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppConstants.mediumSpacing),

          // Recent Activity
          Card(
            elevation: AppConstants.cardElevation,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Recent Quiz Attempts",
                    style: AppFonts.titleLarge.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  ..._buildRecentActivityList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.screenPadding),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(height: AppConstants.smallSpacing),
          Text(
            value,
            style: AppFonts.displayMedium.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppConstants.smallSpacing),
          Text(
            label,
            style: AppFonts.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceChart() {
    if (_students.isEmpty) {
      return Center(
        child: Text(
          "No students enrolled",
          style: AppFonts.bodyLarge.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: 100,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (group) => AppColors.primary.withOpacity(0.8),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${_students[group.x.toInt()].name}\nScore: ${rod.toY.toInt()}%',
                const TextStyle(color: Colors.white),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < _students.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      _students[value.toInt()].name.split(' ').first,
                      style: AppFonts.bodySmall,
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}%',
                  style: AppFonts.bodySmall,
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: _students.asMap().entries.map((entry) {
          final index = entry.key;
          final student = entry.value;
          final averageScore = _averageScores[student.id] ?? 0.0;

          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: averageScore,
                color: _getScoreColor(averageScore),
                width: 20,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(4),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  List<Widget> _buildRecentActivityList() {
    final List<Map<String, dynamic>> recentActivities = [];
    
    for (final student in _students) {
      final studentData = _performanceData[student.id] ?? [];
      for (final attempt in studentData) {
        recentActivities.add({
          'student': student,
          'quizTitle': attempt['quizTitle'],
          'score': attempt['score'],
          'attemptDate': attempt['attemptDate'],
        });
      }
    }
    
    recentActivities.sort((a, b) => (b['attemptDate'] as DateTime).compareTo(a['attemptDate'] as DateTime));
    
    return recentActivities.take(5).map((activity) {
      final student = activity['student'] as Student;
      final score = activity['score'] as double;
      final quizTitle = activity['quizTitle'] as String;
      final attemptDate = activity['attemptDate'] as DateTime;
      
      return ListTile(
        leading: CircleAvatar(
          backgroundColor: _getScoreColor(score).withOpacity(0.2),
          child: Icon(
            Icons.quiz,
            color: _getScoreColor(score),
          ),
        ),
        title: Text(
          student.name,
          style: AppFonts.bodyLarge.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          "$quizTitle • ${score.toInt()}%",
          style: AppFonts.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        trailing: Text(
          "${attemptDate.day}/${attemptDate.month}",
          style: AppFonts.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }).toList();
  }

  Widget _buildStudentsTab() {
    if (_selectedClass == null) {
      return Center(
        child: Text(
          "Select a class to view student performance",
          style: AppFonts.titleLarge.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    if (_students.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: AppConstants.mediumSpacing),
            Text(
              "No students enrolled",
              style: AppFonts.titleLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.screenPadding),
      itemCount: _students.length,
      itemBuilder: (context, index) {
        final student = _students[index];
        final averageScore = _averageScores[student.id] ?? 0.0;
        final attemptCount = _attemptCounts[student.id] ?? 0;
        
        return Card(
          elevation: AppConstants.cardElevation,
          margin: const EdgeInsets.only(bottom: AppConstants.itemSpacing),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(AppConstants.itemSpacing),
            leading: CircleAvatar(
              backgroundColor: _getScoreColor(averageScore).withOpacity(0.2),
              child: Icon(
                Icons.person,
                color: _getScoreColor(averageScore),
              ),
            ),
            title: Text(
              student.name,
              style: AppFonts.bodyLarge.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.email,
                  style: AppFonts.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppConstants.smallSpacing),
                Row(
                  children: [
                    Icon(Icons.trending_up, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: AppConstants.smallSpacing),
                    Text(
                      "Avg: ${averageScore.toStringAsFixed(1)}%",
                      style: AppFonts.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: AppConstants.mediumSpacing),
                    Icon(Icons.quiz, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: AppConstants.smallSpacing),
                    Text(
                      "$attemptCount attempts",
                      style: AppFonts.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            trailing: Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.textSecondary,
            ),
            onTap: () {
              // TODO: Navigate to individual student performance
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Individual performance for ${student.name}"),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildQuizzesTab() {
    if (_selectedClass == null) {
      return Center(
        child: Text(
          "Select a class to view quiz performance",
          style: AppFonts.titleLarge.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    if (_quizzes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.quiz, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: AppConstants.mediumSpacing),
            Text(
              "No quizzes created",
              style: AppFonts.titleLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.screenPadding),
      itemCount: _quizzes.length,
      itemBuilder: (context, index) {
        final quiz = _quizzes[index];
        
        return Card(
          elevation: AppConstants.cardElevation,
          margin: const EdgeInsets.only(bottom: AppConstants.itemSpacing),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(AppConstants.itemSpacing),
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withOpacity(0.2),
              child: Icon(Icons.quiz, color: AppColors.primary),
            ),
            title: Text(
              quiz.title,
              style: AppFonts.bodyLarge.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  quiz.description,
                  style: AppFonts.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppConstants.smallSpacing),
                Row(
                  children: [
                    Icon(Icons.quiz, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: AppConstants.smallSpacing),
                    Text(
                      "${quiz.questions.length} questions",
                      style: AppFonts.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: AppConstants.mediumSpacing),
                    Icon(Icons.timer, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: AppConstants.smallSpacing),
                    Text(
                      "${quiz.timeLimitMinutes} min",
                      style: AppFonts.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            trailing: Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.textSecondary,
            ),
            onTap: () {
              context.router.push(
                TeacherQuizDetailRoute(quizId: quiz.id),
              );
            },
          ),
        );
      },
    );
  }

  double _calculateClassAverage() {
    if (_averageScores.isEmpty) return 0.0;
    return _averageScores.values.reduce((a, b) => a + b) / _averageScores.length;
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: AppColors.primary),
            child: Row(
              children: [
                Icon(Icons.person, size: 50, color: Colors.white),
                SizedBox(width: 12),
                Text(
                  "Teacher Panel",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard, color: AppColors.primary),
            title: const Text("Dashboard"),
            onTap: () {
              Navigator.pop(context);
              context.router.replaceAll([const TeacherDashboardRoute()]);
            },
          ),
          ListTile(
            leading: const Icon(Icons.class_, color: AppColors.primary),
            title: const Text("My Classes"),
            onTap: () {
              Navigator.pop(context);
              context.router.push(const TeacherClassListRoute());
            },
          ),
          ListTile(
            leading: const Icon(Icons.menu_book, color: AppColors.primary),
            title: const Text("Materials"),
            onTap: () {
              Navigator.pop(context);
              context.router.push(const MaterialListRoute());
            },
          ),
          ListTile(
            leading: const Icon(Icons.quiz, color: AppColors.primary),
            title: const Text("Quizzes"),
            onTap: () {
              Navigator.pop(context);
              context.router.push(const QuizListTeacherRoute());
            },
          ),
          ListTile(
            leading: const Icon(Icons.people, color: AppColors.primary),
            title: const Text("Students"),
            onTap: () {
              Navigator.pop(context);
              context.router.push(const StudentListTeacherRoute());
            },
          ),
          ListTile(
            leading: const Icon(Icons.analytics, color: AppColors.primary),
            title: const Text("Performance"),
            onTap: () {
              Navigator.pop(context);
              context.router.push(StudentPerformanceRoute());
            },
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings, color: AppColors.primary),
            title: const Text("Settings"),
            onTap: () {
              Navigator.pop(context);
              context.router.push(const TeacherSettingsRoute());
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout", style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              _logout();
            },
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    await _authService.signOut();
    if (mounted) {
      context.router.replaceAll([const TeacherLoginRoute()]);
    }
  }
}



