import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/flows/teacher/widgets/quiz_card_teacher.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/models/quiz_result.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/services/quiz_result_service.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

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

  late TabController _tabController;
  List<ClassModel> _teacherClasses = [];
  List<Student> _students = [];
  List<QuizModel> _quizzes = [];
  ClassModel? _selectedClass;
  bool _loading = true;
  bool _isLoadingClassData = false;

  // Real performance data maps
  Map<String, List<QuizResult>> _studentResults = {};
  Map<String, double> _averageScores = {};
  Map<String, int> _attemptCounts = {};
  List<Map<String, dynamic>> _recentActivity = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    if (!mounted) return;
    setState(() => _loading = true);

    try {
      final authService = context.read<AuthService>();
      final classService = context.read<ClassService>();
      final user = authService.firebaseUser;

      if (user != null) {
        final classes = await classService.getClassesByTeacher(user.uid);
        if (mounted) setState(() => _teacherClasses = classes);

        ClassModel? initialClass;
        if (widget.classId != null && classes.isNotEmpty) {
          try { initialClass = classes.firstWhere((c) => c.id == widget.classId); }
          catch (e) { initialClass = classes.isNotEmpty ? classes.first : null; }
        } else if (classes.isNotEmpty) {
          initialClass = classes.first;
        }

        if (mounted) setState(() => _selectedClass = initialClass);

        if (_selectedClass != null) {
          await _loadClassData();
        }

        if (mounted) setState(() => _loading = false);
      } else {
        throw Exception("User not authenticated");
      }
    } catch (e) {
      debugPrint("Error loading initial data: $e");
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadClassData() async {
    if (_selectedClass == null) return;
    setState(() => _isLoadingClassData = true);

    try {
      final studentService = context.read<StudentService>();
      final quizService = context.read<QuizService>();
      final quizResultService = context.read<QuizResultService>();

      final studentFutures = _selectedClass!.studentIds
          .map((id) => studentService.getStudentByIdFuture(id))
          .toList();
      final quizFutures = _selectedClass!.quizIds
          .map((id) => quizService.getQuizByIdFuture(id))
          .toList();

      final results = await Future.wait([
        Future.wait(studentFutures),
        Future.wait(quizFutures),
      ]);

      final students = (results[0] as List<Student?>).whereType<Student>().toList();
      final quizzes = (results[1] as List<QuizModel?>).whereType<QuizModel>().toList();

      // 2. Fetch REAL Results from DB
      final Map<String, List<QuizResult>> resultsMap = {};
      final List<Map<String, dynamic>> activityList = [];

      for (var quiz in quizzes) {
        final quizResults = await quizResultService.getResultsByQuiz(quiz.id);

        for (var result in quizResults) {
          if (!resultsMap.containsKey(result.studentId)) {
            resultsMap[result.studentId] = [];
          }
          resultsMap[result.studentId]!.add(result);

          // Find student object for name
          Student? student;
          try {
            student = students.firstWhere((s) => s.id == result.studentId);
          } catch (_) {}

          if (student != null) {
            activityList.add({
              'student': student,
              'quizTitle': quiz.title,
              'score': result.score,
              'date': result.completedAt
            });
          }
        }
      }

      // 3. Calculate Averages
      final Map<String, double> averagesMap = {};
      final Map<String, int> attemptsMap = {};

      for (var student in students) {
        final myResults = resultsMap[student.id] ?? [];
        attemptsMap[student.id] = myResults.length;

        if (myResults.isNotEmpty) {
          final total = myResults.fold(0.0, (sum, r) => sum + r.score);
          averagesMap[student.id] = total / myResults.length;
        } else {
          averagesMap[student.id] = 0.0;
        }
      }

      if (mounted) {
        setState(() {
          _students = students;
          _quizzes = quizzes;
          _studentResults = resultsMap;
          _averageScores = averagesMap;
          _attemptCounts = attemptsMap;
          _recentActivity = activityList;
          _recentActivity.sort((a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));
        });
      }

    } catch (e) {
      debugPrint("Error loading class data: $e");
    } finally {
      if (mounted) setState(() => _isLoadingClassData = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Performance"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Overview", icon: Icon(Icons.analytics_outlined)),
            Tab(text: "Students", icon: Icon(Icons.people_outline)),
            Tab(text: "Quizzes", icon: Icon(Icons.quiz_outlined)),
          ],
        ),
      ),
      drawer: const CommonDrawer(),
      body: Column(
        children: [
          _buildFilterSection(theme),
          Expanded(
            child: _loading || _isLoadingClassData
                ? const LoadingIndicator()
                : TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(theme),
                _buildStudentsTab(theme),
                _buildQuizzesTab(theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.mediumSpacing),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outline.withOpacity(0.2)),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.filter_list, color: theme.colorScheme.primary),
          const SizedBox(width: AppConstants.smallSpacing),
          Text("Filter by class:", style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
          const SizedBox(width: AppConstants.itemSpacing),
          Expanded(
            child: DropdownButtonFormField<ClassModel?>(
              value: _selectedClass,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                isDense: true,
              ),
              hint: const Text("Select Class"),
              items: _teacherClasses.map((classModel) {
                return DropdownMenuItem(
                  value: classModel,
                  child: Text(classModel.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedClass = value);
                _loadClassData();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(ThemeData theme) {
    if (_selectedClass == null) return const EmptyStateWidget(message: "Select a class", icon: Icons.analytics);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.screenPadding),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Expanded(child: _buildStatItem(theme, "Students", "${_students.length}", Icons.people, Colors.blue)),
                const SizedBox(width: 8),
                Expanded(child: _buildStatItem(theme, "Avg Score", "${_calculateClassAverage().toInt()}%", Icons.score, Colors.green)),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(height: 300, child: _buildPerformanceChart(theme)),
          const SizedBox(height: 16),

          if (_recentActivity.isEmpty)
            const Text("No recent attempts")
          else
            ..._recentActivity.take(5).map((act) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text("${act['student'].name}"),
                subtitle: Text("Quiz: ${act['quizTitle']}"),
                trailing: Text("${(act['score'] as double).toInt()}%"),
                leading: Icon(Icons.check_circle, color: _getScoreColor(act['score'], theme)),
              ),
            ))
        ],
      ),
    );
  }

  Widget _buildStatItem(ThemeData theme, String label, String value, IconData icon, Color color) {
    return Column(children: [Icon(icon, color: color, size: 30), Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)), Text(label)]);
  }

  Widget _buildPerformanceChart(ThemeData theme) {
    if (_students.isEmpty) return const Center(child: Text("No Data"));
    return BarChart(
        BarChartData(
            barGroups: _students.asMap().entries.map((e) {
              return BarChartGroupData(x: e.key, barRods: [BarChartRodData(toY: _averageScores[e.value.id] ?? 0, color: Colors.blue, width: 15)]);
            }).toList(),
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30)),
              bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (val, _) {
                if (val.toInt() < _students.length) return Padding(padding: const EdgeInsets.only(top: 5), child: Text(_students[val.toInt()].name.split(' ')[0].substring(0, 3)));
                return const Text('');
              })),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            )
        )
    );
  }

  Widget _buildStudentsTab(ThemeData theme) {
    if (_students.isEmpty) return const Center(child: Text("No Students"));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _students.length,
      itemBuilder: (ctx, i) => Card(
        child: ListTile(
          leading: CircleAvatar(child: Text(_students[i].name[0])),
          title: Text(_students[i].name),
          subtitle: Text("Avg: ${_averageScores[_students[i].id]?.toInt() ?? 0}%"),
          trailing: Text("${_attemptCounts[_students[i].id]} attempts"),
        ),
      ),
    );
  }

  Widget _buildQuizzesTab(ThemeData theme) {
    if (_quizzes.isEmpty) return const Center(child: Text("No Quizzes"));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _quizzes.length,
      itemBuilder: (ctx, i) => QuizCardTeacher(
        quiz: _quizzes[i],
        onView: () {},
        onDelete: () async {
          await context.read<QuizService>().deleteQuiz(_quizzes[i].id);
          _loadClassData();
        },
      ),
    );
  }

  double _calculateClassAverage() {
    if (_averageScores.isEmpty) return 0.0;
    return _averageScores.values.reduce((a, b) => a + b) / _averageScores.length;
  }

  Color _getScoreColor(double score, ThemeData theme) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }
}