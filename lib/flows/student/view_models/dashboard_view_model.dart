import 'package:flutter/material.dart';
import 'package:scholar_path/models/student_model.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/services/student_service.dart';
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/services/quiz_service.dart';


class DashboardViewModel extends ChangeNotifier {
  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  Student? _currentStudent;
  Student? get currentStudent => _currentStudent;

  int _quizBadgeCount = 0;
  int get quizBadgeCount => _quizBadgeCount;

  List<MaterialModel> _materials = [];
  List<MaterialModel> get materials => _materials;

  final StudentService _studentService = StudentService();
  final MaterialService _materialService = MaterialService();
  final QuizService _quizService = QuizService();

  void setCurrentIndex(int index) {
    if (_currentIndex != index) {
      _currentIndex = index;
      notifyListeners();
    }
  }

  Future<void> loadCurrentStudent(String uid) async {
    _currentStudent = await _studentService.getStudent(uid);
    notifyListeners();

    if (_currentStudent != null) {
      _subscribeMaterials(uid);
      _updateQuizBadge();
    }
  }

  void _subscribeMaterials(String studentId) {
    _materialService.getMaterialsByStudent(studentId).listen((data) {
      _materials = data;
      notifyListeners();
    });
  }

  void _updateQuizBadge() async {
    if (_currentStudent == null || _currentStudent!.classIds.isEmpty) return;

    int pendingCount = 0;

    for (String classId in _currentStudent!.classIds) {
      // Stream to get quizzes for each class
      final quizzesStream = _quizService.getQuizzesByClass(classId);
      quizzesStream.listen((quizzes) {
        final classPending = quizzes
            .where((q) => !_currentStudent!.attemptedQuizzes.contains(q.id))
            .length;
        pendingCount += classPending;
        _quizBadgeCount = pendingCount;
        notifyListeners();
      });
    }
  }
}
