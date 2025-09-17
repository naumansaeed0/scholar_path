import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/repositories/quiz_repository.dart';

class QuizService {
  final QuizRepository _repo = QuizRepository();

  // Add a new quiz
  Future<void> addQuiz(Quiz quiz) async {
    await _repo.addQuiz(quiz);
  }

  // Get a quiz by its ID
  Future<Quiz?> getQuiz(String id) async {
    return await _repo.getQuizById(id);
  }

  // Stream all quizzes
  Stream<List<Quiz>> getAllQuizzes() {
    return _repo.getAllQuizzes();
  }

  // Stream quizzes filtered by class ID
  Stream<List<Quiz>> getQuizzesByClass(String classId) {
    return _repo.getQuizzesByClass(classId);
  }

  // Update a quiz by ID
  Future<void> updateQuiz(String id, Map<String, dynamic> data) async {
    await _repo.updateQuiz(id, data);
  }

  // Delete a quiz by ID
  Future<void> deleteQuiz(String id) async {
    await _repo.deleteQuiz(id);
  }
}
