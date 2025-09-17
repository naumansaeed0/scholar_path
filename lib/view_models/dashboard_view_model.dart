import 'package:flutter/material.dart';

class DashboardViewModel extends ChangeNotifier {
  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  // Example badge count, can be moved here if it's dynamic
  int _quizBadgeCount = 2; // Assuming this might still be needed or become dynamic
  int get quizBadgeCount => _quizBadgeCount;

  void setCurrentIndex(int index) {
    if (_currentIndex != index) {
      _currentIndex = index;
      notifyListeners();
    }
  }

  // If badge count needs to be updatable
  void setQuizBadgeCount(int count) {
    if (_quizBadgeCount != count) {
      _quizBadgeCount = count;
      notifyListeners();
    }
  }
}
