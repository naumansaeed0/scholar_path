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
  List<Quiz> _quizzes = [];

  StreamSubscription? _materialsSub;
  StreamSubscription? _quizzesSub;

  Student? get currentStudent => _currentStudent;
  List<MaterialModel> get materials => _materials;
  List<Quiz> get quizzes => _quizzes;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadCurrentStudent(String uid) async {
    // prevent unnecessary reloads
    if (_currentStudent != null && _currentStudent!.id == uid) return;

    _isLoading = true;
    notifyListeners();

    _currentStudent = await _studentService.getStudent(uid);

    _materialsSub?.cancel();
    _quizzesSub?.cancel();

    if (_currentStudent != null) {
      _materialsSub = _materialService
          .getMaterialsByStudent(_currentStudent!.id)
          .listen((mats) {
        _materials = mats;
        notifyListeners();
      });

      if (_currentStudent!.classIds.isNotEmpty) {
        _quizzesSub = _quizService
            .getQuizzesByClass(_currentStudent!.classIds.first)
            .listen((qs) {
          _quizzes = qs;
          notifyListeners();
        });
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
