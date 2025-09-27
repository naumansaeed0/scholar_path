import 'package:scholar_path/models/quiz_result.dart';
import 'package:scholar_path/repositories/quiz_result_repository.dart';

class QuizResultService {
  final QuizResultRepository _quizResultRepository = QuizResultRepository();

  // ----------------- CRUD -----------------

  Future<void> addResult(QuizResult result) async {
    await _quizResultRepository.addResult(result);
  }

  Future<QuizResult?> getResult(String id) async {
    return await _quizResultRepository.getResultById(id);
  }

  Future<List<QuizResult>> getAllResults() async {
    return await _quizResultRepository.getAllResults();
  }

  Future<void> updateResult(QuizResult result) async {
    await _quizResultRepository.updateResult(result);
  }

  Future<void> deleteResult(String id) async {
    await _quizResultRepository.deleteResult(id);
  }

  // ----------------- EXTRA METHODS -----------------

  Future<List<QuizResult>> getResultsByStudent(String studentId) async {
    return await _quizResultRepository.getResultsByStudent(studentId);
  }

  Future<List<QuizResult>> getResultsByQuiz(String quizId) async {
    return await _quizResultRepository.getResultsByQuiz(quizId);
  }
}
