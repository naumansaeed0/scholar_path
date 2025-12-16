// lib/flows/student/view_models/dashboard_view_model.dart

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
import 'package:scholar_path/services/generate_quiz_service.dart'; // Assuming this service is also injected later

class DashboardViewModel extends ChangeNotifier {
  final StudentService _studentService;
  final MaterialService _materialService;
  final QuizService _quizService;
  final TaskService _taskService;
  final QuizResultService _quizResultService;
  // Note: GenerateQuizService will need to be injected into the constructor too for the generate button to work
  // final GenerateQuizService _generateQuizService; // Add this when wiring up DI

  DashboardViewModel(
      this._studentService,
      this._materialService,
      this._quizService,
      this._taskService,
      this._quizResultService,
      // this._generateQuizService, // Add this to the constructor when updating the DI setup
      );

  Student? _currentStudent;
  List<MaterialModel> _materials = [];
  List<QuizModel> _quizzes = [];
  List<StudyTask> _studyTasks = [];
  List<QuizResult> _quizResults = [];
  double _overallMasteryScore = 0.0;
  bool _isLoading = false;

  Student? get currentStudent => _currentStudent;
  List<MaterialModel> get materials => _materials;
  List<QuizModel> get quizzes => _quizzes;
  List<StudyTask> get studyTasks => _studyTasks;
  List<QuizResult> get quizResults => _quizResults;
  double get overallMasteryScore => _overallMasteryScore;
  bool get isLoading => _isLoading;

  void _setLoading(bool value) {
    if (_isLoading == value) return;
    _isLoading = value;
    notifyListeners();
  }

  Future<void> loadCurrentStudent(String uid, {bool forceRefresh = false}) async {
    // FIX: Assuming getStudentById returns a Future<Student?>
    if (!forceRefresh && _currentStudent != null && _currentStudent!.id == uid && !_isLoading) {
      return;
    }

    _setLoading(true);

    try {
      // 1. Load Student
      // FIX: Await the student service call
      _currentStudent = await _studentService.getStudentById(uid);


      if (_currentStudent != null) {

        // A. Fetch Personal Uploads
        final personalMaterialsFuture = _materialService.getMaterialsByStudent(_currentStudent!.id);

        // B. Fetch Materials for enrolled classes (Parallel)
        final classMaterialsFutures = _currentStudent!.classIds
            .map((classId) => _materialService.getMaterialsByClass(classId))
            .toList();

        // 2. Run all main fetches in parallel
        final results = await Future.wait([
          personalMaterialsFuture,              // Index 0: Personal Materials
          Future.wait(classMaterialsFutures),   // Index 1: Class Materials (List of Lists)
          _fetchQuizzesForStudent(_currentStudent!), // Index 2: Quizzes (FIXED BELOW)
          _taskService.getUpcomingTasks(_currentStudent!.id), // Index 3: Tasks
          _quizResultService.getResultsByStudent(_currentStudent!.id), // Index 4: Results
        ]);

        final personalMats = results[0] as List<MaterialModel>;
        final classMatsLists = results[1] as List<List<MaterialModel>>;

        // Flatten the list of lists into one list of materials
        final classMats = classMatsLists.expand((i) => i).toList();

        // Combine them (Personal + Class)
        _materials = [...personalMats, ...classMats];

        // Assign other results
        _quizzes = results[2] as List<QuizModel>;
        _studyTasks = results[3] as List<StudyTask>;
        _quizResults = results[4] as List<QuizResult>;

        // 3. Calculate Progress
        _calculateMasteryScore();
      } else {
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

  Future<List<QuizModel>> _fetchQuizzesForStudent(Student student) async {
    // ------------------------------------
    // FIX: Combine class-assigned and personal quizzes
    // ------------------------------------
    final List<Future<List<QuizModel>>> fetchFutures = [];

    // 1. Fetch Quizzes assigned by teachers to enrolled classes
    for (var classId in student.classIds) {
      fetchFutures.add(_quizService.getQuizzesByClass(classId));
    }

    // 2. Fetch Quizzes created by the student themselves (e.g., AI generated)
    fetchFutures.add(_quizService.getQuizzesByStudent(student.id));

    // Run all fetches in parallel
    final results = await Future.wait(fetchFutures);

    // Flatten the list of lists into one list of quizzes
    final allQuizzes = results.expand((list) => list).toList();

    // Remove duplicates (optional but safe)
    final uniqueQuizzes = allQuizzes.toSet().toList();

    return uniqueQuizzes;
  }

  void _calculateMasteryScore() {
    if (_quizResults.isEmpty) {
      _overallMasteryScore = 0.0;
      notifyListeners();
      return;
    }
    double totalScore = 0.0;
    for (var result in _quizResults) {
      // Assuming result.score is a percentage 0-100 for simplicity in this calculation
      // If result.score is number correct, the ViewModel needs result.totalQuestions
      // to calculate the percentage first. We'll stick to the existing summation.
      totalScore += result.score;
    }
    double averageScore = totalScore / _quizResults.length;
    _overallMasteryScore = averageScore.clamp(0.0, 100.0);
    notifyListeners();
  }

  void _resetState() {
    _currentStudent = null;
    _materials = [];
    _quizzes = [];
    _studyTasks = [];
    _quizResults = [];
    _overallMasteryScore = 0.0;
  }
}