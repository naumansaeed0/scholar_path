import 'dart:async';
import 'package:flutter/material.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/models/study_task_model.dart';
import 'package:scholar_path/models/quiz_result.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/services/task_service.dart';
import 'package:scholar_path/services/quiz_result_service.dart';

class DashboardViewModel extends ChangeNotifier {
  // Services obtained via Dependency Injection
  final StudentService _studentService;
  final MaterialService _materialService;
  final QuizService _quizService;
  final TaskService _taskService;
  final QuizResultService _quizResultService;

  // Constructor for Dependency Injection
  DashboardViewModel(
      this._studentService,
      this._materialService,
      this._quizService,
      this._taskService,
      this._quizResultService,
      );

  // --- State ---
  Student? _currentStudent;
  List<MaterialModel> _materials = [];
  List<QuizModel> _quizzes = [];
  List<StudyTask> _studyTasks = [];
  List<QuizResult> _quizResults = [];
  double _overallMasteryScore = 0.0;
  bool _isLoading = false;

  // --- Getters ---
  Student? get currentStudent => _currentStudent;
  List<MaterialModel> get materials => _materials;
  List<QuizModel> get quizzes => _quizzes;
  List<StudyTask> get studyTasks => _studyTasks;
  List<QuizResult> get quizResults => _quizResults;
  double get overallMasteryScore => _overallMasteryScore;
  bool get isLoading => _isLoading;

  // --- Private State Setter ---
  void _setLoading(bool value) {
    if (_isLoading == value) return;
    _isLoading = value;
    notifyListeners();
  }

  /// Loads the student profile and associated data.
  /// Set [forceRefresh] to true to reload data even if the user ID hasn't changed.
  Future<void> loadCurrentStudent(String uid, {bool forceRefresh = false}) async {
    // Logic to prevent unnecessary reloads unless forced
    if (!forceRefresh && _currentStudent != null && _currentStudent!.id == uid && !_isLoading) {
      return;
    }

    _setLoading(true);

    try {
      // 1. Load Student (Uses Cache-First via Service/Repo)
      _currentStudent = _studentService.getStudentById(uid);

      if (_currentStudent != null) {
        // 2. Load associated lists (Network calls via Services/Repos)
        // Run fetches in parallel for better performance
        final results = await Future.wait([
          _materialService.getMaterialsByStudent(_currentStudent!.id),
          _fetchQuizzesForStudent(_currentStudent!),
          _taskService.getUpcomingTasks(_currentStudent!.id),
          _quizResultService.getResultsByStudent(_currentStudent!.id),
        ]);

        _materials = results[0] as List<MaterialModel>;
        _quizzes = results[1] as List<QuizModel>;
        _studyTasks = results[2] as List<StudyTask>;
        _quizResults = results[3] as List<QuizResult>;

        // 3. Calculate Progress
        _calculateMasteryScore();

      } else {
        // Handle case where student data couldn't be loaded
        print("⚠️ DashboardViewModel: Student with ID $uid not found.");
        _resetState();
      }
    } catch (e) {
      print("❌ DashboardViewModel - loadCurrentStudent Error: $e");
      _resetState();
    } finally {
      _setLoading(false);
    }
  }

  /// Helper to fetch quizzes safely
  Future<List<QuizModel>> _fetchQuizzesForStudent(Student student) async {
    return await _quizService.getQuizzesByStudent(student.id);
  }

  /// Calculates the average score from quiz results.
  void _calculateMasteryScore() {
    if (_quizResults.isEmpty) {
      _overallMasteryScore = 0.0;
      notifyListeners();
      return;
    }

    double totalScore = 0.0;
    for (var result in _quizResults) {
      totalScore += result.score;
    }

    double averageScore = totalScore / _quizResults.length;
    _overallMasteryScore = averageScore.clamp(0.0, 100.0);
    notifyListeners();
  }

  /// Resets the ViewModel state.
  void _resetState() {
    _currentStudent = null;
    _materials = [];
    _quizzes = [];
    _studyTasks = [];
    _quizResults = [];
    _overallMasteryScore = 0.0;
  }
}