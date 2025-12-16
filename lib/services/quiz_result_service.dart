// lib/services/quiz_result_service.dart

import 'package:scholar_path/models/quiz_result.dart';
import 'package:scholar_path/repositories/quiz_result_repository.dart';

class QuizResultService {
  final QuizResultRepository _repository;

  QuizResultService(this._repository);

  /// Saves a new quiz result to the database
  Future<void> addQuizResult(QuizResult result) async {
    await _repository.addResult(result);
  }

  /// Get all results for a specific student
  Future<List<QuizResult>> getResultsByStudent(String studentId) async {
    return await _repository.getResultsByStudent(studentId);
  }

  /// Get all results for a specific quiz (for Teacher stats)
  Future<List<QuizResult>> getResultsByQuiz(String quizId) async {
    return await _repository.getResultsByQuiz(quizId);
  }
}