import 'dart:async';
import 'package:flutter/material.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/services/quiz_service.dart';

class DashboardViewModel extends ChangeNotifier {
  final StudentService _studentService = StudentService();
  final MaterialService _materialService = MaterialService();
  final QuizService _quizService = QuizService();

  Student? _currentStudent;
  List<MaterialModel> _materials = [];
  List<QuizModel> _quizzes = [];

  StreamSubscription? _materialsSub;
  StreamSubscription? _quizzesSub;

  Student? get currentStudent => _currentStudent;
  List<MaterialModel> get materials => _materials;
  List<QuizModel> get quizzes => _quizzes;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadCurrentStudent(String uid) async {
    // prevent unnecessary reloads
    if (_currentStudent != null && _currentStudent!.id == uid) return;

    _isLoading = true;
    notifyListeners();

    _currentStudent = await _studentService.getStudentById(uid);

    _materialsSub?.cancel();
    _quizzesSub?.cancel();

    if (_currentStudent != null) {
      // One-off loads remain Future-based
      _materials = await _materialService.getMaterialsByStudent(_currentStudent!.id);
      notifyListeners();

      if (_currentStudent!.classIds.isNotEmpty) {
        _quizzes = await _quizService.getQuizzesByClass(_currentStudent!.classIds.first);
        notifyListeners();
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _materialsSub?.cancel();
    _quizzesSub?.cancel();
    super.dispose();
  }
}
