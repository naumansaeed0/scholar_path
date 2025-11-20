import 'package:flutter/material.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/services/quiz_result_service.dart';

class ActivityItem {
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final IconData icon;
  final Color color;
  ActivityItem({required this.title, required this.subtitle, required this.timestamp, required this.icon, required this.color});
}

class TeacherDashboardViewModel extends ChangeNotifier {
  final ClassService _classService;
  final StudentService _studentService;
  final QuizService _quizService;
  final QuizResultService _quizResultService;

  TeacherDashboardViewModel(this._classService, this._studentService, this._quizService, this._quizResultService);

  List<ActivityItem> _activities = [];
  List<ActivityItem> get activities => _activities;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadDashboardData(String teacherId) async {
    _isLoading = true;
    // notifyListeners(); // Optional: only if you want loading spinner every time

    try {
      List<ActivityItem> items = [];
      // 1. Fetch Quizzes
      // In a real app, query by date. Here we fetch all and filter.
      // Using the stream method but taking first value to act like future
      final quizzes = await _quizService.getQuizzesByTeacherStream(teacherId).first;

      for (var quiz in quizzes) {
        // Add Quiz Created Activity
        items.add(ActivityItem(
          title: "Quiz Created",
          subtitle: quiz.title,
          timestamp: quiz.createdAt,
          icon: Icons.quiz,
          color: Colors.blue,
        ));

        // 2. Fetch Results for this quiz (Simulated recent activity)
        // This part can be slow without backend aggregation
        final results = await _quizResultService.getResultsByQuiz(quiz.id);
        if (results.isNotEmpty) {
          items.add(ActivityItem(
            title: "Quiz Attempts",
            subtitle: "${results.length} students attempted ${quiz.title}",
            timestamp: results.last.completedAt, // Most recent
            icon: Icons.assignment_turned_in,
            color: Colors.green,
          ));
        }
      }

      // Sort by date desc
      items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      _activities = items;

    } catch (e) {
      print("Error loading dashboard: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}